# Fury's Account Sync: code notes

Longer explanations of how the code works. They used to sit in the code as comments;
the code keeps a short line and the full text lives here. Grouped by file, in file order.

## AddonCopy.lua

Above `local function SubKeep(keep, k)`:

```text
Kept parts as a tree
keep is nil (nothing kept), or a table where keep[k] == true keeps part k as each account has it
and keep[k] == { ... } keeps some of the parts inside k. keep["*"] stands for every key at that
step. The flat lists of earlier versions ({ log = true }) are trees one step deep.
```

Above `local function Fingerprint(value, keep)`:

```text
What was copied already
Some addons change their own settings a little every time they load: HarvestMap turns its pin
colors into color objects and works out pin sizes, and the game moves the chat window to fit
the screen. Right after a copy those parts no longer match the main's, although nothing on the
main changed. Before 1.0.1 that showed as "1 part differs" again and again, and every Apply
copied the same thing and asked for another UI reload. Now a fingerprint of what was copied is
kept per account: a part is listed again only when the main's own settings changed since.
```

Above `local function IsHarvest(name)`:

```text
HarvestMap
HarvestMap doesn't use the usual layout. Its settings sit in Harvest_SavedVars.account under the
account name without the "@", and it only uses them when its own "account-wide settings" option
is on. Otherwise every character has its own, and there is nothing to copy for the account.
```

Above `function AS.UndoRecord()`:

```text
The record of what copying replaced on this account: for each addon, the settings the account
had before the FIRST copy. Later copies don't overwrite that, so undo goes back to the account's
own settings and not just to the previous copy. Filled by the two copy functions below and stored
with AS.KeepUndo.
```

Above `function AS.MainLayoutPlan()`:

```text
The main account's other characters: they take the main character's chat window,
frame rate and ping meter and quest tracker. HUD positions are kept once per account, so they are
the same on every character here already.
The main character's layout parts that differ on the character you're on: { key, name }.
```

Above `function AS.TrimPChatLayouts()`:

```text
PChat keeps each character's chat window in chatConfSync, by character
id. Copies before this version took the main's list to every account (it is kept per account
now, Rules.lua), so every account held every character's chat window: about 6 MB of his saved
file, loaded at each login. At each login this drops the characters that aren't on this
account. pChat never reads them here. "lastChar" (what pChat gives a new character) stays.
Only when pChat's settings are ticked for copying, and only once the game lists this account's
characters, the one you are on included.
```

## Builds.lua

Above `local function LinkToFields(link)`:

```text
A build as one line of text, to copy to another PC or hand to a friend
FASB1;name;class;P=ids;B=ids;C=ids;Q=slot:kind:id,...;G=slot:link fields,...
Item links are kept as their number fields only, joined with "_", so the text holds no link
characters and survives a chat box, a note or a forum post.
```

## FurysAccountSync.lua

Above `FurysAccountSync = {`:

```text
Fury's Account Sync
Makes your other accounts on this PC match your main one: game settings, keybinds, chat look,
addon settings and window layout, plus character builds you can load onto any character.
The separate Windows tool does the same for addon settings with the game closed, including
addons that aren't turned on for an account.

Saved data lives in one file that every account on this PC shares (SavedVariables are per PC,
not per account), so an alt can read the snapshot the main account took.
```

Above `function AS.IsMainChar()`:

```text
The main character is the one on the main account whose keybinds the others copy, and the
only one an automatic snapshot comes from. Before 0.5.7 every character of the main snapshotted
at logout, so a character without your addon keys could wipe them from the snapshot.
Snapshots older than 0.5.7 only kept the character's name.
```

## Snapshot.lua

Above `local function ForEachSetting(panel, fn)`:

```text
Reading the game's Settings pages
The game keeps every option shown in its Settings menu in ZO_SharedOptions_SettingsData,
by page, then setting group, then setting. We read the list from there instead of keeping our own,
so new options the game adds are picked up without an update.
```

Above `local function AddonStamp(snap)`:

```text
Two times on a snapshot
snap.time  when the game settings, keybinds and chat look in it last changed. A character has
           the latest snapshot when it copied at or after this time.
snap.seen  when the main last took a snapshot at all, changed or not. Addon settings are not in
           the snapshot (they are read from the main's own saved settings), so the other
           accounts look at them again after every play session of the main.
Before 1.0.4 an automatic snapshot got a new time at every loading screen even when nothing had
changed, so every other account always looked behind.
```

## Plan.lua

Above `function AS.Plan(gameOnly, skipAddons, keysOnly, settingsOnly)`:

```text
What would change on this account
Returns a plan: { settings = { {s, i, v, t, old, page} }, unbind = {...}, bind = {...}, steal = {...},
                  keysMissing = n, chat = bool, chatData = {...}, addons = {...}, layout = {...} }
unbind: slots the main has empty. bind: slots that get the main's key. steal: slots outside the
snapshot that hold a key the main uses for something else, cleared so the key can move.
addons and layout: see AddonCopy.lua. gameOnly leaves those two out.
keysOnly: just the keybinds (the main account's other characters).
settingsOnly: just the ticked Settings pages and chat look (the main account's other characters).
```

## CopyHere.lua

Above `function AS.CopyKeysHere(auto, after)`:

```text
The main account's other characters. The game keeps keybinds per character, so a key set on
the main character is missing on the others. This gives the character you're on the main
character's keybinds, game and addon keys alike. Only keybinds: nothing else is touched.
auto: called at login. Quiet when nothing differs.
```

## Profiles.lua, ProfileCompare.lua, ProfilesTab.lua

```text
Settings profiles
A profile is a snapshot of the game's own settings under a name (sv.profiles), with only the ticked parts.
sv.profilesOn[character id] = { name, normal, touched, ... }: which character is on a profile, and "normal", its setup
from before the first switch. A second switch keeps that first "normal", so Back to normal always goes to the start.
"touched" collects every part (keybinds, sound ...) a switch changed; Back to normal puts exactly those parts back.
Settings the game keeps once per PC or per account are changed for the other characters too. A character that switches
while another one is on a profile takes those shared values from the other one's "normal" (TakeSharedNormal), else a
recording value would be saved as normal.
While any character is on a profile all syncing waits (I.SyncWaits), on every account: snapshot, Apply and the
copies at login would otherwise carry the profile to the other accounts or put normal back over it.
Characters that would have saved or copied something by themselves say so at login (SyncsByItself in Login.lua).
setup.windows = the spots of Quality of Life's chat windows and Loot History (QOL.WindowSpots, QOL.MoveWindows), held with
"layout". They are PC-wide there, so another character's normal comes from TakeSharedNormal, and no UI reload is needed.
Two game windows: each keeps its own copy of the saved data from when its UI loaded and writes all of it at zone
changes, reloads and logout. A window loaded before the switch can write profilesOn (and "normal") away; an addon can't
read the file again, so the texts say to use one window.
A character that no longer exists is dropped at login (DropGoneProfiles), else syncing would wait for ever.
Window spots only load with a UI reload: the pop-up comes first, and Cancel changes nothing at all.
Video is left out: which video settings hold without a restart has to be measured in the game first.
```

## Rules.lua

Above `local AS = FurysAccountSync`:

```text
Fury's Account Sync - what each addon keeps in its saved data
Keyed by the name of the addon's saved variable (the "## SavedVariables:" line of its manifest).
  "settings"        the main's account-wide settings are copied to the other accounts
  { keep = {...} }  the same, but these parts stay as each account has them (stats, logs, history)
  { layout = "harvest", keep = {} }  HarvestMap's own layout, see AddonCopy.lua
  "data"            never copied (inventories, knowledge, history, guild data)
  "own"             this addon, the base game, or an addon this one replaces
  A kept part can be a path into the settings, "modules.bank.ledger", and "*" stands for any key
  at that step ("modules.*.settingsVersion"). Only the in-game copy reads paths.
An addon that isn't listed is left alone. The Windows tool uses the same list.
Fury's own addons are not copied (see AS.Rule below), except Guild Toolset's settings.
```

Above `FuryGMT_SV = { keep = {`:

```text
Guild Toolset keeps its settings per account, in one table with the
account's guild records. Its settings are copied; the records stay as each account has them.
So does everything that acts or sends mail by itself: auto-demote, raffle confirmation mails
sent without a click, welcome mails sent without a click. Each account turns those on itself.
The list of guilds with alerts and the two "open the report at login" switches stay too: accounts
are in different guilds, and on older installs a guild that is not on the list counts as on.
The Guild rules of a guild the main is not in stay as well ("+" in the keep list).
Since 2027.01.01.01 sv.what.guildList (off) copies the guild list too: AS.CopyRule then leaves
AS.GUILD_LIST out of the keep tree. Undo always treats the list as kept and puts it back from
item.guildList, noted before the first copy that replaced it, so the switch can change in between.
```

Above `if key ~= nil and rawget(_G, key) == nil then key = nil end`:

```text
the global it stopped at is gone: start over (names already found are kept). The walk only
stops on a global that held a table, so this look never touches one of the game's private
functions (reading one from addon code is an error). .04 stopped on anything
but a function, and the game hands private functions to the walk as something else.
```

Above `LibFury.Prebuild({ function()`:

```text
The walk is done ahead of time, once you stand idle after login (LibFury.Prebuild).
Only where its result will be shown without asking (addon
copying on, on an account that is not the main), and last in the line (order 9), so the other
addons' windows no longer wait behind it. The settings page and the report still finish the
walk on demand (AS.UnlistedAddons).
```

## Walkthrough.lua

Above `local AS = FurysAccountSync`:

```text
Start here in LibFury's guide window (opts.dots, T.Guide): short steps, one big idea each, at most six real
switches with a plain line under each (hint), and a recap with three things to remember on the last step. It opens
with the /fas window the first time on a new install, with the Start here button, the settings page and /fas start.
Every switch reads and writes the same saved setting as the settings page; nothing turns itself on, and (suggested)
is only a word. T.Guide is made with the theme, so the file-level G is filled in when the guide is first shown.
The last step has no recap list: it says what to do next on this account and what is ticked to copy.
The long addon list and the three "same on all characters" switches stay in the settings.
```
