# Fury's Account Sync - Windows tool, engine
# Reads and writes ESO SavedVariables files. Used by FurysAccountSync.ps1 (the window).
#
# Safety rules built in here:
#   - Files are read and written byte for byte (Latin-1), so text in any language survives untouched.
#   - A file is only edited if reading it and writing it back unchanged gives exactly the same bytes.
#   - Every written file is read back and checked. Any failure restores the whole folder from the backup.
#   - Only the chosen alt accounts' sections change. The main account's addon settings are never
#     written. The "Chat, meters, quest tracker, HUD" box, when ticked, also sets the main account's
#     other characters (0.2.10).

$ErrorActionPreference = 'Stop'

if (-not ('FuryAS.Node' -as [type])) {
$fasSource = @'
using System;
using System.Collections.Generic;
using System.Text;
using System.Runtime.InteropServices;

namespace FuryAS
{
    // 0.2.8: the few Windows calls the window needs to come to the front. They used to be built in
    // a second step of their own; here they are built together with the rest, which saves time at start.
    public static class Win
    {
        [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
        [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
        [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr processId);
        [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint first, uint second, bool attach);
        [DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
        [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    }

    // 0.2.9: what MapAccounts found in one saved variable.
    public class AccountMap
    {
        public bool Any;
        public bool Wide;
        public bool PerCharacter;
    }

    // 0.2.8: one saved file as read from disk. Error is set when it is left alone.
    public class Read
    {
        public string Path;
        public string Name;
        public string Text;
        public SvFile File;
        public string Error;
    }

    // One value in a SavedVariables file: a table (ordered keys) or a plain value kept as its raw text.
    public class Node
    {
        public bool IsTable;
        public string Raw;                         // plain values: exactly as written in the file
        public List<string> Keys;                  // tables: raw key text, e.g. "\"@Furyous\"" or "12"
        public List<Node> Values;

        public static Node NewTable()
        {
            Node n = new Node();
            n.IsTable = true;
            n.Keys = new List<string>();
            n.Values = new List<Node>();
            return n;
        }

        public int IndexOf(string key)
        {
            if (!IsTable) return -1;
            for (int i = 0; i < Keys.Count; i++) if (Keys[i] == key) return i;
            return -1;
        }

        public Node Get(string key)
        {
            int i = IndexOf(key);
            return i < 0 ? null : Values[i];
        }

        public void Set(string key, Node value)
        {
            int i = IndexOf(key);
            if (i < 0) { Keys.Add(key); Values.Add(value); }
            else Values[i] = value;
        }

        public void Remove(string key)
        {
            int i = IndexOf(key);
            if (i >= 0) { Keys.RemoveAt(i); Values.RemoveAt(i); }
        }

        public Node Clone()
        {
            Node n = new Node();
            n.IsTable = IsTable;
            n.Raw = Raw;
            if (IsTable)
            {
                n.Keys = new List<string>(Keys);
                n.Values = new List<Node>(Values.Count);
                foreach (Node v in Values) n.Values.Add(v.Clone());
            }
            return n;
        }

        public string ToText()
        {
            StringBuilder sb = new StringBuilder();
            Sv.Write(sb, this, 0, "\n");
            return sb.ToString();
        }
    }

    // A whole file: one or more "Name =" assignments.
    public class SvFile
    {
        public List<string> Names = new List<string>();
        public List<Node> Roots = new List<Node>();
        public string Newline = "\n";             // the game writes Windows line endings
        public bool Compact;                      // the file is written with no spaces or line breaks at all
        public string Between = "";               // compact files: what stands between two assignments
        public string Tail = "";                  // compact files: what follows the last assignment

        public Node Get(string name)
        {
            int i = Names.IndexOf(name);
            return i < 0 ? null : Roots[i];
        }
    }

    public static class Sv
    {
        // ---------------- reading ----------------
        class Reader
        {
            public string T; public int P;
            public Reader(string t) { T = t; P = 0; }

            public void Ws()
            {
                while (P < T.Length && (T[P] == ' ' || T[P] == '\t' || T[P] == '\r' || T[P] == '\n')) P++;
            }

            public bool AtEnd() { Ws(); return P >= T.Length; }

            public char Peek() { Ws(); if (P >= T.Length) throw Fail("unexpected end of file"); return T[P]; }

            public void Expect(char c)
            {
                if (Peek() != c) throw Fail("expected '" + c + "'");
                P++;
            }

            public Exception Fail(string what)
            {
                int line = 1;
                for (int i = 0; i < P && i < T.Length; i++) if (T[i] == '\n') line++;
                return new FormatException(what + " on line " + line);
            }

            public string Word()
            {
                Ws();
                int s = P;
                while (P < T.Length && (char.IsLetterOrDigit(T[P]) || T[P] == '_')) P++;
                if (P == s) throw Fail("expected a name");
                return T.Substring(s, P - s);
            }

            public string StringLit()
            {
                Ws();
                int s = P;
                if (T[P] != '"') throw Fail("expected a string");
                P++;
                while (P < T.Length && T[P] != '"')
                {
                    if (T[P] == '\\') P++;
                    P++;
                }
                if (P >= T.Length) throw Fail("unterminated string");
                P++;
                return T.Substring(s, P - s);
            }

            public string Atom()
            {
                Ws();
                int s = P;
                while (P < T.Length)
                {
                    char c = T[P];
                    if (c == ',' || c == '}' || c == ']' || c == ' ' || c == '\t' || c == '\r' || c == '\n') break;
                    P++;
                }
                if (P == s) throw Fail("expected a value");
                return T.Substring(s, P - s);
            }

            public Node Value()
            {
                char c = Peek();
                if (c == '{') return Table();
                Node n = new Node();
                n.Raw = (c == '"') ? StringLit() : Atom();
                return n;
            }

            public Node Table()
            {
                Expect('{');
                Node t = Node.NewTable();
                while (true)
                {
                    char c = Peek();
                    if (c == '}') { P++; return t; }
                    Expect('[');
                    string key = (Peek() == '"') ? StringLit() : Atom();
                    Expect(']');
                    Expect('=');
                    Node v = Value();
                    t.Keys.Add(key);
                    t.Values.Add(v);
                    if (Peek() == ',') P++;
                }
            }
        }

        public static SvFile Parse(string text)
        {
            Reader r = new Reader(text);
            SvFile f = new SvFile();
            if (text.Contains("\r\n")) f.Newline = "\r\n";
            // Newer game versions save these files with no spaces or line breaks at all: Name={["k"]=1,}
            int endOfLast = -1;
            while (!r.AtEnd())
            {
                if (endOfLast >= 0 && f.Names.Count == 1) f.Between = text.Substring(endOfLast, r.P - endOfLast);
                string name = r.Word();
                if (f.Names.Count == 0 && r.P + 1 < text.Length && text[r.P] == '=' && text[r.P + 1] == '{') f.Compact = true;
                r.Expect('=');
                f.Names.Add(name);
                f.Roots.Add(r.Value());
                endOfLast = r.P;
            }
            if (endOfLast >= 0) f.Tail = text.Substring(endOfLast);
            return f;
        }

        // ---------------- writing (the game's own layout) ----------------
        public static void Write(StringBuilder sb, Node n, int indent, string nl)
        {
            if (!n.IsTable) { sb.Append(n.Raw); return; }
            sb.Append(nl).Append(' ', indent).Append('{');
            for (int i = 0; i < n.Keys.Count; i++)
            {
                sb.Append(nl).Append(' ', indent + 4).Append('[').Append(n.Keys[i]).Append("] = ");
                Write(sb, n.Values[i], indent + 4, nl);
                sb.Append(',');
            }
            sb.Append(nl).Append(' ', indent).Append('}');
        }

        public static void WriteCompact(StringBuilder sb, Node n)
        {
            if (!n.IsTable) { sb.Append(n.Raw); return; }
            sb.Append('{');
            for (int i = 0; i < n.Keys.Count; i++)
            {
                sb.Append('[').Append(n.Keys[i]).Append("]=");
                WriteCompact(sb, n.Values[i]);
                sb.Append(',');
            }
            sb.Append('}');
        }

        public static string Serialize(SvFile f)
        {
            StringBuilder sb = new StringBuilder();
            if (f.Compact)
            {
                for (int i = 0; i < f.Names.Count; i++)
                {
                    if (i > 0) sb.Append(f.Between);
                    sb.Append(f.Names[i]).Append('=');
                    WriteCompact(sb, f.Roots[i]);
                }
                sb.Append(f.Tail);
                return sb.ToString();
            }
            for (int i = 0; i < f.Names.Count; i++)
            {
                sb.Append(f.Names[i]).Append(" =");
                Write(sb, f.Roots[i], 0, f.Newline);
                sb.Append(f.Newline);
            }
            return sb.ToString();
        }

        // 0.2.8: reads and checks one file. The same rule as before: a file is only used if writing
        // it back unchanged gives exactly the text that was read.
        public static Read ReadOne(string path)
        {
            Read r = new Read();
            r.Path = path;
            r.Name = System.IO.Path.GetFileName(path);
            r.Text = "";
            try
            {
                r.Text = Encoding.GetEncoding(28591).GetString(System.IO.File.ReadAllBytes(path));
                SvFile f = Parse(r.Text);
                if (Serialize(f) != r.Text) r.Error = "its layout is unusual, so it is left alone";
                else r.File = f;
            }
            catch (Exception e)
            {
                r.Error = "it can't be read (" + e.Message + ")";
            }
            return r;
        }

        // 0.2.8: reads all the files at once, one per processor core, instead of one after another.
        // The result is in the order of the paths given.
        public static Read[] ReadMany(string[] paths)
        {
            Read[] all = new Read[paths.Length];
            System.Threading.Tasks.Parallel.For(0, paths.Length, delegate(int i) { all[i] = ReadOne(paths[i]); });
            return all;
        }

        // 0.2.9: how one saved variable is laid out for the accounts on this PC (was PowerShell, and
        // the slowest part of reading the folder): which accounts have a section, whether any of
        // them has an account-wide part, and whether any keeps parts per character.
        public static AccountMap MapAccounts(Node root, string[] accounts)
        {
            AccountMap map = new AccountMap();
            if (root == null || !root.IsTable) return map;
            foreach (Node profile in root.Values)
            {
                if (!profile.IsTable) continue;
                foreach (string acct in accounts)
                {
                    Node node = profile.Get("\"" + acct + "\"");
                    if (node == null || !node.IsTable) continue;
                    map.Any = true;
                    for (int k = 0; k < node.Keys.Count; k++)
                    {
                        if (!node.Values[k].IsTable) continue;
                        if (node.Keys[k] == "\"$AccountWide\"") map.Wide = true; else map.PerCharacter = true;
                    }
                }
            }
            return map;
        }

        public static bool Same(Node a, Node b)
        {
            if (a == null || b == null) return a == b;
            return a.ToText() == b.ToText();
        }
    }
}
'@
    # 0.2.9 (Albert: "0.2.8's faster start doesn't seem faster"): building the code above took a
    # second or more at every start, because Windows starts its C# compiler each time. Now it is
    # built once into a small file in %LOCALAPPDATA%\FurysAccountSync and loaded from there at the
    # next start. The file's name carries a fingerprint of the code, so a new version builds its own
    # and the old one is removed. Anything that goes wrong there falls back to building it as before.
    $fasLoaded = $false
    try {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hash = -join ($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($fasSource)) | Select-Object -First 8 | ForEach-Object { $_.ToString('x2') })
        $fasDir = Join-Path $env:LOCALAPPDATA 'FurysAccountSync'
        $fasDll = Join-Path $fasDir ('FuryAS-' + $hash + '.dll')
        if (-not (Test-Path -LiteralPath $fasDll)) {
            [void][System.IO.Directory]::CreateDirectory($fasDir)
            Get-ChildItem -LiteralPath $fasDir -Filter 'FuryAS-*.dll' -File -ErrorAction SilentlyContinue | ForEach-Object {
                try { Remove-Item -LiteralPath $_.FullName -Force } catch { }
            }
            Add-Type -Language CSharp -TypeDefinition $fasSource -OutputAssembly $fasDll -OutputType Library
        }
        if (-not ('FuryAS.Node' -as [type])) { Add-Type -LiteralPath $fasDll }
        $fasLoaded = [bool]('FuryAS.Node' -as [type])
    } catch {
        $fasLoaded = $false
        try { if ($fasDll -and -not ('FuryAS.Node' -as [type])) { Remove-Item -LiteralPath $fasDll -Force } } catch { }
    }
    if (-not $fasLoaded -and -not ('FuryAS.Node' -as [type])) { Add-Type -Language CSharp -TypeDefinition $fasSource }
}

$script:Latin1 = [System.Text.Encoding]::GetEncoding(28591)

# ---------------------------------------------------------------------------------------------
# Where things are
# ---------------------------------------------------------------------------------------------
# When the newest saved file in a SavedVariables folder was written, or $null when there is none.
function Get-FasNewestWrite([string]$folder) {
    if (-not (Test-Path -LiteralPath $folder)) { return $null }
    $newest = Get-ChildItem -LiteralPath $folder -Filter '*.lua' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($newest) { return $newest.LastWriteTime }
    return $null
}

# 0.2.15: the megaservers that have saved files on this PC, for the window's Server picker:
# @( @{ Name = 'NA'; Live = ...\live }, @{ Name = 'EU'; Live = ...\liveeu } ), only those found.
function Get-FasServers {
    $root = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Elder Scrolls Online'
    $found = @()
    foreach ($server in @(@{ Name = 'NA'; Leaf = 'live' }, @{ Name = 'EU'; Leaf = 'liveeu' })) {
        $live = Join-Path $root $server.Leaf
        if (Test-Path -LiteralPath (Join-Path $live 'SavedVariables')) {
            $found += [pscustomobject]@{ Name = $server.Name; Live = $live }
        }
    }
    return ,$found
}

function Get-FasPaths {
    param([string]$Live)
    if (-not $Live) {
        $root = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Elder Scrolls Online'
        $Live = Join-Path $root 'live'
        # 0.2.14: the EU megaserver keeps its files in "liveeu" (NA uses "live"). Only "live" was
        # looked at, so an EU player got "Can't find ...", and a player on both got the NA files
        # without a word. With only one of the two there, that one is used. With both, the one whose
        # saved files were written last, which is the server you played last. -Live picks by hand.
        $eu = Join-Path $root 'liveeu'
        $naTime = Get-FasNewestWrite (Join-Path $Live 'SavedVariables')
        $euTime = Get-FasNewestWrite (Join-Path $eu 'SavedVariables')
        if ($euTime -and ((-not $naTime) -or ($euTime -gt $naTime))) { $Live = $eu }
    }
    # 0.2.14: the EU folder has its own backups and its own remembered choices, so the two
    # servers' backups can never be mixed up in "Restore a backup".
    $tag = ''
    if ((Split-Path $Live -Leaf) -eq 'liveeu') { $tag = ' EU' }
    [pscustomobject]@{
        Live       = $Live
        SavedVars  = Join-Path $Live 'SavedVariables'
        Backups    = Join-Path (Split-Path $Live -Parent) "Fury's Account Sync Backups$tag"
        Choices    = Join-Path (Split-Path $Live -Parent) "Fury's Account Sync choices$tag.json"
    }
}

function Test-GameRunning {
    $running = Get-Process -Name 'eso64', 'eso' -ErrorAction SilentlyContinue
    return [bool]$running
}

# ---------------------------------------------------------------------------------------------
# What each addon's saved file holds. Keyed by the saved variable's name inside the file.
#   settings : copy the main's account-wide section to each alt
#   except   : same, but these parts stay as each alt has them (stats, logs, history, caches)
#   data     : never copied (inventories, knowledge, history, guild data)
#   own      : this tool or something it replaces
# Anything not listed is "unknown" and skipped unless you tick it. The addon's Rules.lua holds the same list.
# ---------------------------------------------------------------------------------------------
$script:Rules = @{
    'AddonSelectorSavedVars'                        = @{ kind = 'settings' }
    'AdvancedFilters_Settings'                      = @{ kind = 'settings' }
    'ArchiveHelperSavedVars'                        = @{ kind = 'settings' }
    'AsquartOsseinCageHelperSavedVariables'         = @{ kind = 'settings' }
    'AutoBindVariables'                             = @{ kind = 'settings' }
    'AutoCategorySavedVars'                         = @{ kind = 'settings' }
    'AutoCatRules'                                  = @{ kind = 'settings' }
    'AutoInviteSettings'                            = @{ kind = 'settings' }
    'AutoRecruitSavedVars'                          = @{ kind = 'settings' }
    'BanditsCompanions_SavedVars'                   = @{ kind = 'settings' }
    'BSCHTKASaved'                                  = @{ kind = 'settings' }
    'BUI_VARS'                                      = @{ kind = 'settings' }
    'CombatInsightsSavedVariables'                  = @{ kind = 'settings' }
    'CombatMetrics_Save'                            = @{ kind = 'settings' }
    'CombatMetronomeSavedVars'                      = @{ kind = 'settings' }
    'CrutchAlertsSavedVariables'                    = @{ kind = 'settings' }
    'DDPositions_Mirror_SavedVars'                  = @{ kind = 'settings' }
    'DDPositions_SavedVars'                         = @{ kind = 'settings' }
    'dolgubonslazysetcraftersavedvars'              = @{ kind = 'settings' }
    'DryzlerElderGeekNetTauntSavedVariables'        = @{ kind = 'settings' }
    'FancyActionBarSV'                              = @{ kind = 'settings' }
    'GroupFinderPlus_SavedVariables'                = @{ kind = 'settings' }
    'GroupManager_Data'                             = @{ kind = 'settings' }
    'HodorReflexesSavedVars'                        = @{ kind = 'settings' }
    'HowToCloudrestVariables'                       = @{ kind = 'settings' }
    'HowToKyneVariables'                            = @{ kind = 'settings' }
    'HowToSunspireVariables'                        = @{ kind = 'settings' }
    'ILeadListVars'                                 = @{ kind = 'settings' }
    'InsatiableHungerBlocker_SV'                    = @{ kind = 'settings' }
    'LBooks_SavedVariables'                         = @{ kind = 'settings' }
    'LibCustomIconsSV'                              = @{ kind = 'settings' }
    'LibScrollableMenu_SavedVars'                   = @{ kind = 'settings' }
    'LPNSavedVars'                                  = @{ kind = 'settings' }
    'MeterskullSettings'                            = @{ kind = 'settings' }
    'MP_SavedGlobal'                                = @{ kind = 'settings' }
    'NowhereVaultSecretSeekerSavedVars'             = @{ kind = 'settings' }
    'OSIStore'                                      = @{ kind = 'settings' }
    'OsseinCageHelperSavedVariables'                = @{ kind = 'settings' }
    'PerfectPixel'                                  = @{ kind = 'settings' }
    'PerfectWeaveSV'                                = @{ kind = 'settings' }
    'PersonalAssistant_SavedVariables'              = @{ kind = 'settings' }
    'PersonalAssistantBanking_SavedVariables'       = @{ kind = 'settings' }
    'PersonalAssistantConsume_SavedVariables'       = @{ kind = 'settings' }
    'PersonalAssistantIntegration_SavedVariables'   = @{ kind = 'settings' }
    'PersonalAssistantJunk_SavedVariables'          = @{ kind = 'settings' }
    'PersonalAssistantLoot_SavedVariables'          = @{ kind = 'settings' }
    'PersonalAssistantRepair_SavedVariables'        = @{ kind = 'settings' }
    'PersonalAssistantWorker_SavedVariables'        = @{ kind = 'settings' }
    'PotionMaker_Data'                              = @{ kind = 'settings' }
    'PowerfulAssaultTrackerSavedVars'               = @{ kind = 'settings' }
    'QcellDreadsailReefHelperSavedVariables'        = @{ kind = 'settings' }
    'QcellRockgroveHelperSavedVariables'            = @{ kind = 'settings' }
    'QuestMap_SavedVariables'                       = @{ kind = 'settings' }
    'RDLVars'                                       = @{ kind = 'settings' }
    'ResistOMeterSettings'                          = @{ kind = 'settings' }
    'RNVars'                                        = @{ kind = 'settings' }
    'SanitysEdgeHelperSavedVariables'               = @{ kind = 'settings' }
    'StudsGroupFinderTweaksVars'                    = @{ kind = 'settings' }
    'SurveyZoneListSavedVariables'                  = @{ kind = 'settings' }
    'Untaunted_Save'                                = @{ kind = 'settings' }
    'VotansMiniMap_Data'                            = @{ kind = 'settings' }
    'WhoPulledVariables'                            = @{ kind = 'settings' }
    'WritWorthyVars'                                = @{ kind = 'settings' }

    'BeamMeUp_SV'                                   = @{ kind = 'except'; keep = @('portCounterPerZone', 'lastPortedZones', 'savedGold', 'initialTimeStamp', 'houseFurnitureCount_LII', 'lastofflineReminder') }
    'CSPSSavedVariables'                            = @{ kind = 'except'; keep = @('charData') }
    'DolgubonsWritCrafterSavedVars'                 = @{ kind = 'except'; keep = @('rewards', 'craftLog', 'writLocations', 'skipItemQuests', 'totalCraftsCount') }
    'EzStalking_SavedVars'                          = @{ kind = 'except'; keep = @('log') }
    'MagicCarpetSavedVars'                          = @{ kind = 'except'; keep = @('EarnedTrophies', 'LastOogyBoogy') }
    'MagicSorter'                                   = @{ kind = 'except'; keep = @('Data') }
    'PCHAT_OPTS'                                    = @{ kind = 'except'; keep = @('LineStrings', 'history') }
    'PortToFriendsHouseVars'                        = @{ kind = 'except'; keep = @('myHousesFavorites') }
    'ResearchAssistant_Settings_Server'             = @{ kind = 'except'; keep = @('acquiredTraits', 'blacksmithCharacter', 'clothierCharacter', 'leatherworkerCharacter', 'weaponsmithCharacter', 'woodworkingCharacter', 'jewelryCraftingCharacter') }
    'SkillLinesSavedVars'                           = @{ kind = 'except'; keep = @('NA Megaserver', 'EU Megaserver') }
    'TamrielTradeCentreVars'                        = @{ kind = 'except'; keep = @('NAData', 'EUData') }
    'USPF_Settings'                                 = @{ kind = 'data' }
    'WizardsWardrobeSV'                             = @{ kind = 'except'; keep = @('accountWideStorage') }
    'XLGearBankerSavedVariables'                    = @{ kind = 'except'; keep = @('gearSetList', 'pages', 'displayingSet', 'displayingPage') }

    'ArmoryStyleManagerData'                        = @{ kind = 'data' }
    'AutomateSavedVars'                             = @{ kind = 'data' }
    'AwesomeGuildStore_Data'                        = @{ kind = 'data' }
    'BUI_REPORTS'                                   = @{ kind = 'data' }
    'CombatInsightsFightDataSV'                     = @{ kind = 'data' }
    'CombatMetricsFightData'                        = @{ kind = 'data' }
    'CraftStore_Account'                            = @{ kind = 'data' }
    'CraftStore_Character'                          = @{ kind = 'data' }
    'DecoTrackSavedVars'                            = @{ kind = 'data' }
    'DSSTSavedVariables'                            = @{ kind = 'data' }
    'EssentialHousingCommunitySavedVars'            = @{ kind = 'data' }
    'FCOItemSaver_Settings'                         = @{ kind = 'data'; why = 'item markers and settings are stored together' }
    'FurnitureCatalogue_Settings'                   = @{ kind = 'data' }
    'Harvest_SavedVars'                             = @{ kind = 'settings'; layout = 'harvest' }
    'IIFA_DATABASE'                                 = @{ kind = 'data' }
    'LeoAltholicSavedVariables'                     = @{ kind = 'data' }
    'LibCharacterKnowledgeData'                     = @{ kind = 'data' }
    'LibCustomNamesSV'                              = @{ kind = 'data' }
    'LibDebugLoggerLog'                             = @{ kind = 'data' }
    'LibDebugLoggerSettings'                        = @{ kind = 'data' }
    'LibHistoire_GuildHistoryCache'                 = @{ kind = 'data' }
    'LibHistoire_Settings'                          = @{ kind = 'data' }
    'MP_ChestData'                                  = @{ kind = 'data' }
    'MP_ThievesTrove'                               = @{ kind = 'data' }
    'PithkaSavedVariables'                          = @{ kind = 'data' }
    'SUPERSTAR'                                     = @{ kind = 'data' }
    'WPamA_SV_Debug'                                = @{ kind = 'data' }
    'WPamA_SV_Main'                                 = @{ kind = 'data' }
    'ZO_InternalIngame_SavedVariables'              = @{ kind = 'data' }

    'AccountSettings_SV'                            = @{ kind = 'own'; why = 'Synced Account Settings, which this replaces' }
    'FurysAccountSync_SV'                           = @{ kind = 'own' }
    'ZO_Ingame_SavedVariables'                      = @{ kind = 'own'; why = 'base game: use the chat and window option' }
    'ZO_Pregame_SavedVariables'                     = @{ kind = 'own' }
}

# Per-character parts of the base game's saved file that make up the chat and window layout.
$script:BaseGameCharacterParts = @('"Chat"', '"PerformanceMeters"', '"ZO_HUDTracker_Manager"')
# Account-wide parts of the same file: where the HUD windows sit after the game's own HUD editor moved them.
$script:BaseGameAccountParts = @('"ZO_HUDManager"')

function Get-Rule([string]$varName) {
    if ($script:Rules.ContainsKey($varName)) { return $script:Rules[$varName] }
    # 0.2.3: Fury's own addons keep their data and settings together, so any name that starts with "Fury"
    # is data and is never copied. They are no longer listed one by one.
    if ($varName.StartsWith('Fury', [System.StringComparison]::Ordinal)) { return @{ kind = 'data'; why = 'data and settings are stored together' } }
    return @{ kind = 'unknown' }
}

function Q([string]$s) { return '"' + $s + '"' }
function UnQ([string]$s) { if ($s.Length -ge 2 -and $s[0] -eq '"') { return $s.Substring(1, $s.Length - 2) } return $s }

# ---------------------------------------------------------------------------------------------
# Reading files
# ---------------------------------------------------------------------------------------------
function Read-SvFile([string]$path) {
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $text = $script:Latin1.GetString($bytes)
    $result = [pscustomobject]@{ Path = $path; Name = [IO.Path]::GetFileName($path); Text = $text; File = $null; Error = $null }
    try {
        $f = [FuryAS.Sv]::Parse($text)
        if ([FuryAS.Sv]::Serialize($f) -ne $text) {
            $result.Error = 'its layout is unusual, so it is left alone'
        } else {
            $result.File = $f
        }
    } catch {
        $result.Error = "it can't be read ($($_.Exception.Message))"
    }
    return $result
}

# The accounts on this PC, spelled the way the game spells them. The base game's own saved file
# lists every account that has logged in here. Addons also keep "@name" keys in places that aren't
# account sections (lists of names, lowercase copies), so those are never used to find accounts.
function Get-FasAccounts($files) {
    $found = New-Object System.Collections.Generic.HashSet[string]
    $zo = $files | Where-Object { $_.Name -eq 'ZO_Ingame.lua' -and $_.File } | Select-Object -First 1
    if ($zo) {
        $root = $zo.File.Get('ZO_Ingame_SavedVariables')
        if ($root -and $root.IsTable) {
            foreach ($profile in $root.Values) {
                if (-not $profile.IsTable) { continue }
                for ($k = 0; $k -lt $profile.Keys.Count; $k++) {
                    if ($profile.Keys[$k].StartsWith('"@') -and $profile.Values[$k].IsTable) { [void]$found.Add((UnQ $profile.Keys[$k])) }
                }
            }
        }
    }
    if ($found.Count -eq 0) {
        # No base game file: take the accounts that have a real account-wide section in any addon's file.
        foreach ($sv in $files) {
            if (-not $sv.File) { continue }
            foreach ($root in $sv.File.Roots) {
                if (-not $root.IsTable) { continue }
                foreach ($profile in $root.Values) {
                    if (-not $profile.IsTable) { continue }
                    for ($k = 0; $k -lt $profile.Keys.Count; $k++) {
                        $node = $profile.Values[$k]
                        if ($profile.Keys[$k].StartsWith('"@') -and $node.IsTable -and $node.IndexOf('"$AccountWide"') -ge 0) {
                            [void]$found.Add((UnQ $profile.Keys[$k]))
                        }
                    }
                }
            }
        }
    }
    return @($found | Sort-Object)
}

# How one saved variable is laid out: which of the known accounts have a section in it, and whether
# any of them has an account-wide part (the part this tool copies).
function Get-AccountMap($root, $accounts) {
    $map = @{ Accounts = @{}; Wide = $false; PerCharacter = $false }
    if (-not $root -or -not $root.IsTable) { return $map }
    foreach ($profile in $root.Values) {
        if (-not $profile.IsTable) { continue }
        foreach ($acct in $accounts) {
            $node = $profile.Get((Q $acct))
            if (-not $node -or -not $node.IsTable) { continue }
            $map.Accounts[$acct] = $true
            for ($k = 0; $k -lt $node.Keys.Count; $k++) {
                if (-not $node.Values[$k].IsTable) { continue }
                if ($node.Keys[$k] -eq '"$AccountWide"') { $map.Wide = $true } else { $map.PerCharacter = $true }
            }
        }
    }
    return $map
}

# Scans the folder: every file, every saved variable in it, its rule and the accounts on this PC.
function Get-FasInventory([string]$savedVars) {
    # 0.2.8: all files are read at once (FuryAS.Sv.ReadMany), which is several times faster.
    $filePaths = [string[]]@(Get-ChildItem -LiteralPath $savedVars -Filter '*.lua' -File | Sort-Object Name | ForEach-Object { $_.FullName })
    $read = @()
    if ($filePaths.Count -gt 0) { $read = @([FuryAS.Sv]::ReadMany($filePaths)) }
    $accounts = @(Get-FasAccounts $read)
    $accountArray = [string[]]$accounts
    $files = @()
    foreach ($sv in $read) {
        $vars = @()
        if ($sv.File) {
            for ($i = 0; $i -lt $sv.File.Names.Count; $i++) {
                $name = $sv.File.Names[$i]
                $map = [FuryAS.Sv]::MapAccounts($sv.File.Roots[$i], $accountArray)
                $rule = Get-Rule $name
                $vars += [pscustomobject]@{
                    Name         = $name
                    Rule         = $rule
                    PerAccount   = $map.Any
                    Wide         = ($map.Wide -or [bool]$rule.layout)
                    PerCharacter = $map.PerCharacter
                }
            }
        }
        $files += [pscustomobject]@{ Sv = $sv; Vars = $vars }
    }
    return [pscustomobject]@{ Files = $files; Accounts = $accounts }
}

# How a file shows in the list. A file can hold several saved variables: settings ones are copied,
# data ones in the same file are always left alone. Only variables with an account-wide part can be
# copied, so a file that keeps everything per character is shown as that.
function Get-FileKind($fileEntry) {
    if ($fileEntry.Sv.Error) { return 'cant' }
    $vars = @($fileEntry.Vars)
    if ($vars.Count -eq 0) { return 'empty' }
    $kinds = @($vars | Where-Object { $_.Wide } | ForEach-Object { $_.Rule.kind })
    $allKinds = @($vars | ForEach-Object { $_.Rule.kind })
    if ($kinds -contains 'settings' -or $kinds -contains 'except') {
        if ($kinds -contains 'except' -or $allKinds -contains 'data' -or $allKinds -contains 'unknown') { return 'except' }
        return 'settings'
    }
    if ($allKinds -contains 'own') { return 'own' }
    if ($allKinds -contains 'data') { return 'data' }
    if ($kinds -contains 'unknown') { return 'unknown' }
    if (@($vars | Where-Object { $_.PerCharacter }).Count -gt 0) { return 'perchar' }
    return 'shared'
}

function Get-KindText([string]$kind, $fileEntry = $null) {
    $text = switch ($kind) {
        'settings' { 'Settings: copied' }
        'except'   { 'Settings: copied (its stats, logs and data stay)' }
        'data'     { 'Data: never copied' }
        'own'      { 'Skipped' }
        'shared'   { 'Already shared by every account' }
        'perchar'  { 'Kept per character: not copied' }
        'unknown'  { 'Unknown: skipped unless ticked' }
        'cant'     { "Can't be read: left alone" }
        default    { 'Nothing to copy' }
    }
    if ($fileEntry -and ($kind -eq 'data' -or $kind -eq 'own')) {
        $why = @($fileEntry.Vars | Where-Object { $_.Rule.why } | ForEach-Object { $_.Rule.why }) | Select-Object -First 1
        if ($why) { $text = "$text ($why)" }
    }
    return $text
}

# Characters the main account has in the base game's file (for the chat and window option).
function Get-MainCharacters($inventory, [string]$main) {
    $zo = $inventory.Files | Where-Object { $_.Sv.Name -eq 'ZO_Ingame.lua' -and $_.Sv.File } | Select-Object -First 1
    if (-not $zo) { return @() }
    $root = $zo.Sv.File.Get('ZO_Ingame_SavedVariables')
    $profile = $root.Get('"Default"')
    if (-not $profile) { return @() }
    $acct = $profile.Get((Q $main))
    if (-not $acct) { return @() }
    return @($acct.Keys | Where-Object { $_ -ne '"$AccountWide"' } | ForEach-Object { UnQ $_ } | Sort-Object)
}

# ---------------------------------------------------------------------------------------------
# Planning: works on in-memory copies only. Nothing is written here.
# ---------------------------------------------------------------------------------------------
# $options: @{ Main = '@x'; Alts = @('@y'); Files = @('BeamMeUp.lua', ...); BaseGameFrom = 'Char Name' or $null }
# BaseGameFrom also goes to the main account's other characters (0.2.10).
# Returns one entry per file that would change: Name, Path, NewText, Changes (list of strings).
function New-FasPlan($inventory, $options) {
    $plan = @()
    $mainKey = Q $options.Main
    foreach ($entry in $inventory.Files) {
        $sv = $entry.Sv
        if (-not $sv.File) { continue }
        $wanted = $options.Files -contains $sv.Name
        $isBase = ($sv.Name -eq 'ZO_Ingame.lua') -and $options.BaseGameFrom
        if (-not $wanted -and -not $isBase) { continue }

        $fileKind = Get-FileKind $entry
        $work = [FuryAS.Sv]::Parse($sv.Text)     # a fresh copy to change
        $changes = New-Object System.Collections.Generic.List[string]

        for ($i = 0; $i -lt $work.Names.Count; $i++) {
            $varName = $work.Names[$i]
            $root = $work.Roots[$i]
            if (-not $root.IsTable) { continue }

            if ($isBase -and $varName -eq 'ZO_Ingame_SavedVariables') {
                $profile = $root.Get('"Default"')
                if (-not $profile) { continue }
                $mainAcct = $profile.Get($mainKey)
                $fromChar = if ($mainAcct) { $mainAcct.Get((Q $options.BaseGameFrom)) } else { $null }
                if (-not $fromChar) { continue }
                $mainWide = $mainAcct.Get('"$AccountWide"')
                foreach ($alt in $options.Alts) {
                    $altAcct = $profile.Get((Q $alt))
                    if (-not $altAcct) { continue }
                    if ($mainWide -and $mainWide.IsTable) {
                        $altWide = $altAcct.Get('"$AccountWide"')
                        if (-not $altWide -or -not $altWide.IsTable) {
                            $altWide = [FuryAS.Node]::NewTable()
                            $altAcct.Set('"$AccountWide"', $altWide)
                        }
                        foreach ($part in $script:BaseGameAccountParts) {
                            $src = $mainWide.Get($part)
                            if (-not $src) { continue }
                            if (-not [FuryAS.Sv]::Same($src, $altWide.Get($part))) {
                                $altWide.Set($part, $src.Clone())
                                $changes.Add("${alt}: HUD positions")
                            }
                        }
                    }
                    for ($c = 0; $c -lt $altAcct.Keys.Count; $c++) {
                        $charKey = $altAcct.Keys[$c]
                        if ($charKey -eq '"$AccountWide"') { continue }
                        $charNode = $altAcct.Values[$c]
                        if (-not $charNode.IsTable) { continue }
                        foreach ($part in $script:BaseGameCharacterParts) {
                            $src = $fromChar.Get($part)
                            if (-not $src) { continue }
                            if (-not [FuryAS.Sv]::Same($src, $charNode.Get($part))) {
                                $charNode.Set($part, $src.Clone())
                                $changes.Add("$alt / $(UnQ $charKey): $(UnQ $part)")
                            }
                        }
                    }
                }
                # 0.2.10: the main account's other characters take the same character from the main.
                $fromKey = Q $options.BaseGameFrom
                for ($c = 0; $c -lt $mainAcct.Keys.Count; $c++) {
                    $charKey = $mainAcct.Keys[$c]
                    if ($charKey -eq '"$AccountWide"' -or $charKey -eq $fromKey) { continue }
                    $charNode = $mainAcct.Values[$c]
                    if (-not $charNode.IsTable) { continue }
                    foreach ($part in $script:BaseGameCharacterParts) {
                        $src = $fromChar.Get($part)
                        if (-not $src) { continue }
                        if (-not [FuryAS.Sv]::Same($src, $charNode.Get($part))) {
                            $charNode.Set($part, $src.Clone())
                            $changes.Add("$($options.Main) / $(UnQ $charKey): $(UnQ $part)")
                        }
                    }
                }
                continue
            }

            if (-not $wanted) { continue }
            $rule = Get-Rule $varName
            if ($rule.kind -eq 'data' -or $rule.kind -eq 'own') { continue }
            if ($rule.kind -eq 'unknown' -and $fileKind -ne 'unknown') { continue }
            if ($rule.layout -eq 'harvest') {
                # HarvestMap's own layout: account.<name without @>. It only uses these settings when
                # its "account-wide settings" option is on, so nothing is copied while the main has it off.
                $acctTable = $root.Get('"account"')
                if (-not $acctTable -or -not $acctTable.IsTable) { continue }
                $mainNode = $acctTable.Get((Q $options.Main.TrimStart('@')))
                if (-not $mainNode -or -not $mainNode.IsTable) { continue }
                $wideFlag = $mainNode.Get('"accountWideSettings"')
                if (-not $wideFlag -or $wideFlag.IsTable -or $wideFlag.Raw.Trim() -ne 'true') { continue }
                foreach ($alt in $options.Alts) {
                    $altKey = Q $alt.TrimStart('@')
                    $altNode = $acctTable.Get($altKey)
                    if ([FuryAS.Sv]::Same($mainNode, $altNode)) { continue }
                    $diff = 0
                    foreach ($k in $mainNode.Keys) {
                        $old = if ($altNode -and $altNode.IsTable) { $altNode.Get($k) } else { $null }
                        if (-not [FuryAS.Sv]::Same($mainNode.Get($k), $old)) { $diff++ }
                    }
                    $created = (-not $altNode)
                    $acctTable.Set($altKey, $mainNode.Clone())
                    $note = if ($created) { 'added' } elseif ($diff -eq 1) { '1 part changed' } else { "$diff parts changed" }
                    $changes.Add("${alt}: $note")
                }
                continue
            }
            $keep = @()
            if ($rule.keep) { $keep = @($rule.keep | ForEach-Object { Q $_ }) }

            for ($p = 0; $p -lt $root.Keys.Count; $p++) {
                $profile = $root.Values[$p]
                if (-not $profile.IsTable) { continue }
                $mainAcct = $profile.Get($mainKey)
                if (-not $mainAcct -or -not $mainAcct.IsTable) { continue }
                $mainWide = $mainAcct.Get('"$AccountWide"')
                if (-not $mainWide -or -not $mainWide.IsTable) { continue }

                foreach ($alt in $options.Alts) {
                    $altKey = Q $alt
                    $altAcct = $profile.Get($altKey)
                    $created = $false
                    if (-not $altAcct) {
                        $altAcct = [FuryAS.Node]::NewTable()
                        $profile.Set($altKey, $altAcct)
                        $created = $true
                    }
                    $altWide = $altAcct.Get('"$AccountWide"')
                    $newWide = $mainWide.Clone()
                    foreach ($k in $keep) {
                        $mine = if ($altWide -and $altWide.IsTable) { $altWide.Get($k) } else { $null }
                        if ($mine) { $newWide.Set($k, $mine.Clone()) } else { $newWide.Remove($k) }
                    }
                    if ([FuryAS.Sv]::Same($newWide, $altWide)) {
                        if ($created) { $profile.Remove($altKey) }
                        continue
                    }
                    $diff = 0
                    foreach ($k in $newWide.Keys) {
                        $old = if ($altWide -and $altWide.IsTable) { $altWide.Get($k) } else { $null }
                        if (-not [FuryAS.Sv]::Same($newWide.Get($k), $old)) { $diff++ }
                    }
                    if ($altWide -and $altWide.IsTable) {
                        foreach ($k in $altWide.Keys) { if ($newWide.IndexOf($k) -lt 0) { $diff++ } }
                    }
                    $altAcct.Set('"$AccountWide"', $newWide)
                    $note = if ($created) { 'added' } elseif ($diff -eq 1) { '1 part changed' } else { "$diff parts changed" }
                    $label = if ($work.Names.Count -gt 1) { "$alt, $varName" } else { $alt }
                    $changes.Add("${label}: $note")
                }
            }
        }

        if ($changes.Count -gt 0) {
            $plan += [pscustomobject]@{
                Name    = $sv.Name
                Path    = $sv.Path
                OldText = $sv.Text
                NewText = [FuryAS.Sv]::Serialize($work)
                Changes = $changes
            }
        }
    }
    return ,$plan
}

# ---------------------------------------------------------------------------------------------
# Backups
# ---------------------------------------------------------------------------------------------
# $prune = $false (0.2.14): the backup made right before a restore removes no older backup. It
# used to, and with a full set of 11 it deleted the oldest of the newest ten, which could be the
# very backup that was picked to be restored.
function New-FasBackup($paths, [string]$label = '', [bool]$prune = $true) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    if (-not (Test-Path -LiteralPath $paths.Backups)) { New-Item -ItemType Directory -Path $paths.Backups | Out-Null }
    $stamp = Get-Date -Format 'yyyy-MM-dd HHmmss'
    $name = "SavedVariables $stamp$label.zip"
    $zip = Join-Path $paths.Backups $name
    [System.IO.Compression.ZipFile]::CreateFromDirectory($paths.SavedVars, $zip, [System.IO.Compression.CompressionLevel]::Optimal, $false)
    # Keep the newest 10 and, always, the oldest one: the first backup is the only copy of the files
    # as they were before this tool ever changed them.
    $allBackups = @(Get-ChildItem -LiteralPath $paths.Backups -Filter 'SavedVariables *.zip' | Sort-Object LastWriteTime -Descending)
    if ($prune -and $allBackups.Count -gt 11) {
        for ($b = 10; $b -le ($allBackups.Count - 2); $b++) { Remove-Item -LiteralPath $allBackups[$b].FullName -Force }
    }
    return $zip
}

# Puts one saved file back from a backup. Returns $true when the backup held that file.
function Restore-FasBackupFile($paths, [string]$zip, [string]$fileName) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
    $found = $false
    try {
        foreach ($e in $archive.Entries) {
            if ($e.FullName -eq $fileName) {
                [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, (Join-Path $paths.SavedVars $fileName), $true)
                $found = $true
            }
        }
    } finally {
        $archive.Dispose()
    }
    return $found
}

function Get-FasBackups($paths) {
    if (-not (Test-Path -LiteralPath $paths.Backups)) { return @() }
    return @(Get-ChildItem -LiteralPath $paths.Backups -Filter 'SavedVariables *.zip' | Sort-Object LastWriteTime -Descending)
}

function Restore-FasBackup($paths, [string]$zip) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($e in $archive.Entries) {
            if (-not $e.Name) { continue }
            $dest = Join-Path $paths.SavedVars $e.FullName
            $dir = Split-Path $dest -Parent
            if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, $dest, $true)
        }
    } finally {
        $archive.Dispose()
    }
}

# ---------------------------------------------------------------------------------------------
# Applying a plan
# ---------------------------------------------------------------------------------------------
# Returns @{ Ok = $true/$false; Backup = path; Message = text }
# The parameter names here must not match any variable of the window script: $onMessage calls back into
# it, and PowerShell would hand that code this function's variables instead of its own.
function Invoke-FasPlan($paths, $plan, [scriptblock]$onMessage) {
    if (Test-GameRunning) { return @{ Ok = $false; Message = 'The game is running. Close it completely, then try again.' } }
    if (-not $plan -or $plan.Count -eq 0) { return @{ Ok = $false; Message = 'Nothing to change.' } }

    # Refuse if any file changed since the preview was made.
    foreach ($item in $plan) {
        $now = $script:Latin1.GetString([System.IO.File]::ReadAllBytes($item.Path))
        if ($now -ne $item.OldText) {
            return @{ Ok = $false; Message = "$($item.Name) changed since the preview. Press Preview again." }
        }
    }

    $backup = New-FasBackup $paths
    & $onMessage "Backed up the SavedVariables folder to $backup"

    $written = @()
    try {
        foreach ($item in $plan) {
            # Check the new text reads back cleanly before it goes anywhere near the real file.
            $check = [FuryAS.Sv]::Parse($item.NewText)
            if ([FuryAS.Sv]::Serialize($check) -ne $item.NewText) { throw "$($item.Name) didn't check out before writing" }

            # 0.2.13: a unique name next to the file (same drive, so the move is one step), and it is
            # removed if anything goes wrong before the move, so no .fas-new file is left behind.
            $tmp = $item.Path + '.' + [guid]::NewGuid().ToString('N') + '.fas-new'
            try {
                [System.IO.File]::WriteAllBytes($tmp, $script:Latin1.GetBytes($item.NewText))
                Move-Item -LiteralPath $tmp -Destination $item.Path -Force
            } finally {
                if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
            }
            $written += $item

            $back = $script:Latin1.GetString([System.IO.File]::ReadAllBytes($item.Path))
            if ($back -ne $item.NewText) { throw "$($item.Name) didn't read back the same after writing" }
            & $onMessage "Wrote $($item.Name)"
        }
    } catch {
        & $onMessage "Problem: $($_.Exception.Message). Putting every file back from the backup."
        Restore-FasBackup $paths $backup
        return @{ Ok = $false; Backup = $backup; Message = "Nothing was changed: $($_.Exception.Message). Everything was restored from the backup." }
    }
    return @{ Ok = $true; Backup = $backup; Message = "Done. $($written.Count) files updated. Backup: $backup" }
}

# ---------------------------------------------------------------------------------------------
# Remembered choices (which addons are ticked, main, alts)
# ---------------------------------------------------------------------------------------------
function Read-FasChoices($paths) {
    if (Test-Path -LiteralPath $paths.Choices) {
        try { return Get-Content -LiteralPath $paths.Choices -Raw | ConvertFrom-Json } catch { }
    }
    return $null
}

function Save-FasChoices($paths, $choices) {
    $choices | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $paths.Choices -Encoding UTF8
}

# The main account the in-game addon was told about, if any.
function Get-FasMainFromAddon($inventory) {
    $f = $inventory.Files | Where-Object { $_.Sv.Name -eq 'FurysAccountSync.lua' -and $_.Sv.File } | Select-Object -First 1
    if (-not $f) { return $null }
    $root = $f.Sv.File.Get('FurysAccountSync_SV')
    if (-not $root) { return $null }
    # Addon 0.6.9 and later keep their settings the standard way, under Default > $AllAccounts > $AccountWide.
    $wide = $root.Get('"Default"')
    if ($wide) { $wide = $wide.Get('"$AllAccounts"') }
    if ($wide) { $wide = $wide.Get('"$AccountWide"') }
    if ($wide) { $root = $wide }
    $main = $root.Get('"main"')
    if ($main -and -not $main.IsTable) { return UnQ $main.Raw }
    return $null
}
