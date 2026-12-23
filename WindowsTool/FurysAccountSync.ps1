# Fury's Account Sync - Windows tool
# Copies your main account's addon settings and the base game's window positions to your other accounts
# on this PC. Run it with the game closed. It backs up first, shows what will change, and can undo.
#
# It only reads and writes files in Documents\Elder Scrolls Online\live\SavedVariables (liveeu for
# the EU megaserver, 0.2.14), plus its own
# backups and choices next to that folder, plus its helper code built once into
# %LOCALAPPDATA%\FurysAccountSync (0.2.9). It never connects to the internet.
#
#   -Live <folder>      use another "live" folder (for example a copy, to try it out)
#   -SelfTest <folder>  for troubleshooting: opens the window, runs a preview for the first other
#                       account, saves a log and a picture of the window into <folder>, and closes.
#                       It never changes a saved file.
#   -KeepConsole        (given to the .cmd file) keep the black console window open while the tool runs
#   -Launch, -Detached  used by the .cmd file: start the tool again without a console window, then leave

param([string]$Live, [string]$SelfTest, [switch]$KeepConsole, [switch]$Launch, [switch]$Detached)

$ErrorActionPreference = 'Stop'
$toolVersion = '0.2.15'

# Anything that goes wrong while the window is being built is shown instead of the window just closing.
# Started by the .cmd file: start this script again in a process of its own with no console window,
# then leave, so the black window closes at once and nothing is left behind when the tool closes.
if ($Launch) {
    $relaunch = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $PSCommandPath + '"'), '-Detached')
    if ($Live) { $relaunch += @('-Live', ('"' + $Live + '"')) }
    Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList $relaunch -WindowStyle Hidden
    exit 0
}

trap {
    $problem = "Fury's Account Sync couldn't start.`n`n$($_.Exception.Message)`n(line $($_.InvocationInfo.ScriptLineNumber))"
    Write-Host $problem
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show($problem, "Fury's Account Sync") | Out-Null
    exit 1
}
. (Join-Path $PSScriptRoot 'FurysAccountSyncEngine.ps1')

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:testing = ($SelfTest -ne '')
$script:problems = 0
$script:logLines = New-Object System.Collections.Generic.List[string]

$paths = Get-FasPaths $Live
if (-not (Test-Path -LiteralPath $paths.SavedVars)) {
    $missing = "Can't find $($paths.SavedVars) (or the EU megaserver's liveeu\SavedVariables).`n`nStart the game once, log in, then close it and try again."
    if ($script:testing) { Write-Output $missing; exit 2 }
    [System.Windows.Forms.MessageBox]::Show($missing, "Fury's Account Sync") | Out-Null
    exit 1
}

# ---- Fury Night colors ----
function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml('#' + $hex) }
$col = @{
    Void = C '07060E'; Panel = C '0F0E1F'; Stripe = C '16142C'; Hover = C '211D46'; Select = C '2D2566'; Edge = C '4A3D99'
    Violet = C 'A08CFF'; Blue = C '5CC2FF'; Text = C 'ECEAF8'; Sub = C 'B4B0D8'; Muted = C '8A86B0'
    Good = C '5EE6A0'; Warn = C 'FFC857'; Bad = C 'FF6B86'
}
$fontBody  = New-Object System.Drawing.Font('Segoe UI', 10)
$fontBold  = New-Object System.Drawing.Font('Segoe UI Semibold', 10)
$fontTitle = New-Object System.Drawing.Font('Palatino Linotype', 20)

# 0.2.12: the window follows the addon's Theme box (Fury's theme or ESO theme). The choice is kept in
# LibFury's saved data: "All my addons" first, then Account Sync's own pick. The ESO theme uses the
# game's own colors (warm greys, parchment text) and a plain title font.
$theme = 'fury'
$libSaved = Join-Path $paths.SavedVars 'LibFury.lua'
if (Test-Path -LiteralPath $libSaved) {
    try {
        $lib  = [IO.File]::ReadAllText($libSaved)
        $look = [regex]::Match($lib, '\["look"\]\s*=\s*\{(?<body>(?:[^{}]|\{[^{}]*\})*)\}')
        if ($look.Success) {
            if ($look.Groups['body'].Value -match '\["all"\]\s*=\s*"eso"') { $theme = 'eso' }
            $own = [regex]::Match($look.Groups['body'].Value, '\["Fury''s Account Sync"\]\s*=\s*"(?<t>fury|eso)"')
            if ($own.Success) { $theme = $own.Groups['t'].Value }
        }
    } catch { }
}
if ($theme -eq 'eso') {
    $col = @{
        Void = C '000000'; Panel = C '0A0A08'; Stripe = C '17160F'; Hover = C '2A2820'; Select = C '3B372A'; Edge = C '5B5545'
        Violet = C 'FFFFFF'; Blue = C 'FFFFFF'; Text = C 'C5C29E'; Sub = C 'A9A68A'; Muted = C '7D7A68'
        Good = C '2DC50E'; Warn = C 'E6C35C'; Bad = C 'D74343'
    }
    $fontTitle = New-Object System.Drawing.Font('Segoe UI Semibold', 18)
}
$cursorWait   = [System.Windows.Forms.Cursors]::WaitCursor
$cursorNormal = [System.Windows.Forms.Cursors]::Default

$tip = New-Object System.Windows.Forms.ToolTip
$tip.AutoPopDelay = 15000
# 0.2.4: hover tips in the Fury Night colors, the same as in the addon: near-black with an indigo edge.
$tip.BackColor = $col.Void; $tip.ForeColor = $col.Text
$tip.OwnerDraw = $true
$tipEdge = New-Object System.Drawing.Pen($col.Edge)
$tip.Add_Draw({
    param($sender, $e)
    try {
        $e.DrawBackground()
        $e.DrawText()
        $e.Graphics.DrawRectangle($tipEdge, 0, 0, ($e.Bounds.Width - 1), ($e.Bounds.Height - 1))
    } catch { }
})

function New-Label($text, $x, $y, $w, $h, $color = $col.Text, $font = $fontBody) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Left = $x; $l.Top = $y; $l.Width = $w; $l.Height = $h
    $l.ForeColor = $color; $l.Font = $font; $l.BackColor = [System.Drawing.Color]::Transparent
    return $l
}

# 0.2.4: the same buttons as in the addon. A normal button is dark with an indigo edge, and lights up
# (violet edge, brighter text) under the mouse. The main button of the window (Apply) is violet.
$buttonLook = @{
    normal = @{ Fill = $col.Stripe; FillOn = $col.Hover; Edge = $col.Edge; EdgeOn = $col.Violet; Text = $col.Sub; TextOn = $col.Text }
    main   = @{ Fill = $col.Violet; FillOn = (C 'B9A9FF'); Edge = $col.Violet; EdgeOn = (C 'CFC3FF'); Text = $col.Panel; TextOn = $col.Void }
}
if ($theme -eq 'eso') {
    $buttonLook.main = @{ Fill = $col.Select; FillOn = (C '4A4536'); Edge = $col.Text; EdgeOn = $col.Violet; Text = $col.Violet; TextOn = $col.Violet }
}
function Set-ButtonLook($b, [bool]$on) {
    $look = $buttonLook[[string]$b.Tag]
    if ($on) {
        $b.BackColor = $look.FillOn; $b.ForeColor = $look.TextOn; $b.FlatAppearance.BorderColor = $look.EdgeOn
    } else {
        $b.BackColor = $look.Fill; $b.ForeColor = $look.Text; $b.FlatAppearance.BorderColor = $look.Edge
    }
}
function New-Button($text, $x, $y, $w, $tipText, $kind = 'normal') {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.Left = $x; $b.Top = $y; $b.Width = $w; $b.Height = 34
    $b.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat; $b.Font = $fontBold
    $b.Tag = $kind
    $b.FlatAppearance.MouseOverBackColor = $buttonLook[$kind].FillOn
    $b.FlatAppearance.MouseDownBackColor = $buttonLook[$kind].FillOn
    Set-ButtonLook $b $false
    $b.Add_MouseEnter({ Set-ButtonLook $this $true })
    $b.Add_MouseLeave({ Set-ButtonLook $this $false })
    $tip.SetToolTip($b, $tipText)
    return $b
}

# ---- window ----
$form = New-Object System.Windows.Forms.Form
$form.Text = "Fury's Account Sync - Windows tool $toolVersion"
$form.ClientSize = New-Object System.Drawing.Size(1000, 780)
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.BackColor = $col.Panel; $form.ForeColor = $col.Text; $form.Font = $fontBody
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle; $form.MaximizeBox = $false

# 0.2.4: the addon's own icon (two arrows in a circle, violet) in front of the title and as the window's
# icon. It is the picture file next to this script; without it the title simply starts at the left.
$titleLeft = 20
$iconFile = Join-Path $PSScriptRoot 'FurysAccountSync.png'
if (Test-Path -LiteralPath $iconFile) {
    $iconSource = [System.Drawing.Image]::FromFile($iconFile)
    $iconBitmap = New-Object System.Drawing.Bitmap($iconSource)
    $iconSource.Dispose()
    $iconBox = New-Object System.Windows.Forms.PictureBox
    $iconBox.Left = 20; $iconBox.Top = 14; $iconBox.Width = 32; $iconBox.Height = 32
    $iconBox.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
    $iconBox.BackColor = [System.Drawing.Color]::Transparent
    $iconBox.Image = $iconBitmap
    $form.Controls.Add($iconBox)
    $form.Icon = [System.Drawing.Icon]::FromHandle($iconBitmap.GetHicon())
    $titleLeft = 60
}
$form.Controls.Add((New-Label "Fury's Account Sync" $titleLeft 10 480 40 $col.Text $fontTitle))
$line = New-Object System.Windows.Forms.Panel
$line.Left = 20; $line.Top = 54; $line.Width = 960; $line.Height = 2; $line.BackColor = $col.Violet
$form.Controls.Add($line)

$gameLabel = New-Label '' 560 20 420 24 $col.Good $fontBold
$gameLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$form.Controls.Add($gameLabel)

# main account
$form.Controls.Add((New-Label 'Copy from (your main account):' 20 70 230 24 $col.Sub))
$mainBox = New-Object System.Windows.Forms.ComboBox
$mainBox.Left = 250; $mainBox.Top = 67; $mainBox.Width = 220
$mainBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
$mainBox.BackColor = $col.Void; $mainBox.ForeColor = $col.Text; $mainBox.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$tip.SetToolTip($mainBox, 'The account the others should look like. Its addon settings are never changed.')
$form.Controls.Add($mainBox)

# 0.2.15: Server picker. Only there when this PC has saved files for both megaservers. The tool
# opens on the server you played last; picking the other one starts the tool again on that
# server's folder (its own accounts, backups and remembered choices), so nothing of the two mixes.
$servers = Get-FasServers
if ($servers.Count -gt 1 -and -not $script:testing) {
    $form.Controls.Add((New-Label 'Server:' 500 70 60 24 $col.Sub))
    $serverBox = New-Object System.Windows.Forms.ComboBox
    $serverBox.Left = 560; $serverBox.Top = 67; $serverBox.Width = 70
    $serverBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $serverBox.BackColor = $col.Void; $serverBox.ForeColor = $col.Text; $serverBox.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    foreach ($server in $servers) { [void]$serverBox.Items.Add($server.Name) }
    $serverNow = -1
    for ($i = 0; $i -lt $servers.Count; $i++) {
        if ($servers[$i].Live.TrimEnd('\') -ieq $paths.Live.TrimEnd('\')) { $serverNow = $i }
    }
    $serverBox.SelectedIndex = $serverNow
    $script:serverShown = $serverNow
    $tip.SetToolTip($serverBox, "The megaserver whose saved files this window works on. Each server has its own accounts, backups and remembered choices. Picking the other one opens the tool again on that server.")
    $serverBox.Add_SelectedIndexChanged({
        $pick = $serverBox.SelectedIndex
        if ($pick -lt 0 -or $pick -eq $script:serverShown) { return }
        $again = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $PSCommandPath + '"'), '-Detached', '-Live', ('"' + $servers[$pick].Live + '"'))
        Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList $again -WindowStyle Hidden
        $form.Close()
    })
    $form.Controls.Add($serverBox)
}

# alts
$form.Controls.Add((New-Label 'Copy to these accounts:' 20 108 260 24 $col.Blue $fontBold))
$altList = New-Object System.Windows.Forms.CheckedListBox
$altList.Left = 20; $altList.Top = 134; $altList.Width = 260; $altList.Height = 212
$altList.CheckOnClick = $true; $altList.BackColor = $col.Void; $altList.ForeColor = $col.Text
$altList.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$tip.SetToolTip($altList, 'Tick the accounts that should copy the main. Accounts that have never logged in with an addon still get its settings.')
$form.Controls.Add($altList)
$btnAllAlts = New-Button 'Tick all' 20 352 126 'Ticks every account in the list above.'
$btnNoAlts  = New-Button 'Tick none' 154 352 126 'Unticks every account in the list above.'
$form.Controls.Add($btnAllAlts); $form.Controls.Add($btnNoAlts)

# base game
$form.Controls.Add((New-Label 'Base game:' 20 400 260 24 $col.Blue $fontBold))
$baseCheck = New-Object System.Windows.Forms.CheckBox
$baseCheck.Text = 'Chat, meters, quest tracker, HUD'; $baseCheck.Left = 20; $baseCheck.Top = 426; $baseCheck.Width = 260
$baseCheck.ForeColor = $col.Text
$tip.SetToolTip($baseCheck, "Copies the place and size of the chat window, and the place of the quest tracker and the frame rate and ping meters, from one of your main's characters to every character on the ticked accounts and to the main account's other characters. Also copies where the HUD windows sit that the main moved in the game's own HUD editor (kept once per account).")
$form.Controls.Add($baseCheck)
$form.Controls.Add((New-Label 'from this character:' 38 454 240 22 $col.Sub))
$charBox = New-Object System.Windows.Forms.ComboBox
$charBox.Left = 38; $charBox.Top = 478; $charBox.Width = 242
$charBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
$charBox.BackColor = $col.Void; $charBox.ForeColor = $col.Text; $charBox.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$tip.SetToolTip($charBox, "The main's character whose chat window, meters and quest tracker positions the others get, the main account's other characters included. HUD positions come from the main account whichever character you pick.")
$form.Controls.Add($charBox)

$note = New-Label ("Game settings, keybinds and chat colors are copied in game by the Fury's Account Sync addon. " +
    "Graphics and sound are already shared by every account on this PC.") 20 516 260 100 $col.Muted
$form.Controls.Add($note)

# addons
$form.Controls.Add((New-Label 'Addons:' 300 108 70 24 $col.Blue $fontBold))
$form.Controls.Add((New-Label 'Warning: copying addon settings can break an addon. Tick with care and keep the backup.' 372 108 608 24 $col.Bad $fontBold))
$list = New-Object System.Windows.Forms.ListView
$list.Left = 300; $list.Top = 134; $list.Width = 680; $list.Height = 440
$list.View = [System.Windows.Forms.View]::Details; $list.CheckBoxes = $true; $list.FullRowSelect = $true
$list.BackColor = $col.Void; $list.ForeColor = $col.Text
$list.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
[void]$list.Columns.Add('Saved file', 220)
[void]$list.Columns.Add('What happens', 336)
[void]$list.Columns.Add('Will change', 100)
$tip.SetToolTip($list, 'Ticked addons copy their settings from the main. Data (inventories, knowledge, guild history and the like) is never copied, even if ticked.')
$form.Controls.Add($list)

$btnAllAddons = New-Button 'Tick all settings' 300 582 160 'Ticks every addon whose settings can be copied.'
$btnNoAddons  = New-Button 'Tick none' 468 582 110 'Unticks every addon.'
$btnRestoreOne = New-Button 'Restore the selected addon from a backup...' 586 582 394 'Click an addon in the list so its row is highlighted, then press this. It puts only that addon''s saved file back from a backup you pick. Every other addon stays as it is.'
$form.Controls.Add($btnAllAddons); $form.Controls.Add($btnNoAddons); $form.Controls.Add($btnRestoreOne)

# On the very first start only these well-known addons are ticked. The rest can be ticked a few at a time.
$starterFiles = @('BanditsUserInterface.lua', 'FancyActionBar+.lua', 'CombatMetrics.lua', 'HodorReflexes.lua', 'CrutchAlerts.lua',
    'RaidNotifier.lua', 'PerfectPixel.lua', 'AdvancedFilters.lua', 'AutoCategory.lua', 'OdySupportIcons.lua', 'CombatMetronome.lua',
    'PersonalAssistant.lua', 'PersonalAssistantBanking.lua', 'PersonalAssistantConsume.lua', 'PersonalAssistantIntegration.lua',
    'PersonalAssistantJunk.lua', 'PersonalAssistantLoot.lua', 'PersonalAssistantRepair.lua', 'PersonalAssistantWorker.lua')

# actions
$btnPreview = New-Button 'Preview' 20 630 140 'Works out exactly what would change. Nothing is written.'
$btnApply   = New-Button 'Apply' 168 630 140 'Backs up the whole SavedVariables folder, then writes the changes shown in the preview. Press Preview first.' 'main'
$btnRestore = New-Button 'Restore a backup...' 316 630 190 'Puts every saved file back the way it was in a backup. Your current files are backed up first.'
$btnFolder  = New-Button 'Open backups folder' 514 630 190 'Opens the folder that holds the backups.'
$btnHowTo   = New-Button 'How it works' 712 630 268 'Shows the steps in order: pick the main, tick accounts, Preview, Apply.'
$form.Controls.AddRange(@($btnPreview, $btnApply, $btnRestore, $btnFolder, $btnHowTo))

$logBox = New-Object System.Windows.Forms.TextBox
$logBox.Left = 20; $logBox.Top = 674; $logBox.Width = 960; $logBox.Height = 94
$logBox.Multiline = $true; $logBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical; $logBox.ReadOnly = $true
$logBox.BackColor = $col.Void; $logBox.ForeColor = $col.Sub
$logBox.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$form.Controls.Add($logBox)

# Every line also goes into a text file next to this script, so nothing is lost when the window closes.
$script:logFile = Join-Path $PSScriptRoot 'FurysAccountSync-log.txt'
$script:logFileOk = $true
# The log file keeps its newest 500 lines once it passes 200 KB, so it can't grow for ever.
if (-not $script:testing) {
    try {
        if ((Test-Path -LiteralPath $script:logFile) -and ((Get-Item -LiteralPath $script:logFile).Length -gt 204800)) {
            $oldLines = [System.IO.File]::ReadAllLines($script:logFile)
            $newest = [string[]]@($oldLines | Select-Object -Last 500)
            [System.IO.File]::WriteAllLines($script:logFile, $newest)
        }
    } catch {
        $script:logFileOk = $true
    }
}
function Log([string]$text) {
    $stamped = (Get-Date -Format 'HH:mm:ss') + '  ' + $text
    $script:logLines.Add($stamped)
    $script:logBox.AppendText($stamped + "`r`n")
    if ($script:logFileOk -and -not $script:testing) {
        try {
            [System.IO.File]::AppendAllText($script:logFile, ((Get-Date -Format 'yyyy-MM-dd ') + $stamped + "`r`n"))
        } catch {
            $script:logFileOk = $false
        }
    }
}

# A problem is shown in a message as well: a line in the box at the bottom is easy to miss.
function Show-Problem([string]$text) {
    Log $text
    if (-not $script:testing) {
        [System.Windows.Forms.MessageBox]::Show($text, "Fury's Account Sync", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
    }
}

# A hint (nothing ticked, game still running) is shown in a message too, for the same reason.
function Show-Info([string]$text) {
    Log $text
    if (-not $script:testing) {
        [System.Windows.Forms.MessageBox]::Show($text, "Fury's Account Sync", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
    }
}

$howToText = @(
    "How it works",
    "",
    "1. Play on your main account until everything looks right, then close the game completely.",
    "2. 'Copy from' at the top is your main account. Its addon settings are never changed. The 'Chat, meters, quest tracker, HUD' box, if ticked, also sets the main account's other characters.",
    "3. Tick the accounts to copy to, on the left.",
    "4. Look over the addon list. On the first start only a small set of well-known addons is ticked. Tick more a few at a time and check them in game. White rows are settings and are copied. Grey rows are data (inventories, history and the like) and are never copied. Yellow rows are addons this tool doesn't know: tick one only if you know it holds settings.",
    "5. Press Preview. It shows what would change. Nothing is written.",
    "",
    "WARNING: copying addon settings can break an addon. Some addons keep things that belong to one account or one character in with their settings. Copy with care: untick anything you are unsure about, check your addons in game afterwards, and use 'Restore a backup...' if one misbehaves.",
    "",
    "6. Press Apply. The whole SavedVariables folder is backed up first.",
    "7. Log in on each account.",
    "",
    "To undo, press 'Restore a backup...' and pick the backup from before.",
    "",
    "Game settings, keybinds and chat colors are copied in game, by the Fury's Account Sync addon (/fas)."
) -join "`n"

function Show-HowTo {
    if ($script:testing) { return }
    [System.Windows.Forms.MessageBox]::Show($howToText, "Fury's Account Sync - How it works", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
}

# Runs one button's work. If anything goes wrong the reason goes in the log instead of being lost.
function Guard([scriptblock]$work) {
    try {
        & $work
    } catch {
        $script:problems++
        $form.Cursor = $cursorNormal
        Show-Problem ("Something went wrong: {0} (line {1})" -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber)
    }
}

# ---- state ----
$script:inventory = $null
$script:plan = $null
$script:loading = $false
$script:choices = Read-FasChoices $paths

function Update-GameStatus {
    if (Test-GameRunning) {
        $gameLabel.Text = 'The game is running: close it before applying'
        $gameLabel.ForeColor = $col.Bad
        return $false
    }
    $gameLabel.Text = 'Game closed: ready'
    $gameLabel.ForeColor = $col.Good
    return $true
}

function Invalidate-Plan {
    $script:plan = $null
    foreach ($item in $list.Items) { $item.SubItems[2].Text = '' }
}

function Get-TickedAlts {
    $out = @()
    foreach ($a in $altList.CheckedItems) { $out += [string]$a }
    return $out
}

function Get-TickedFiles {
    $out = @()
    foreach ($item in $list.CheckedItems) { $out += $item.Text }
    return $out
}

function Test-CanTick([string]$kind) {
    return ($kind -eq 'settings' -or $kind -eq 'except' -or $kind -eq 'unknown')
}

function Fill-Characters {
    $charBox.Items.Clear()
    if ($mainBox.SelectedItem) {
        foreach ($c in (Get-MainCharacters $script:inventory ([string]$mainBox.SelectedItem))) { [void]$charBox.Items.Add($c) }
    }
    $saved = $script:choices
    if ($saved -and $saved.baseFrom -and $charBox.Items.Contains($saved.baseFrom)) {
        $charBox.SelectedItem = $saved.baseFrom
    } elseif ($charBox.Items.Count -gt 0) {
        $charBox.SelectedIndex = 0
    }
}

function Fill-Alts {
    $altList.Items.Clear()
    $ticked = @()
    $saved = $script:choices
    if ($saved -and $saved.alts) { $ticked = @($saved.alts) }
    foreach ($a in $script:inventory.Accounts) {
        if ($a -eq [string]$mainBox.SelectedItem) { continue }
        $i = $altList.Items.Add($a)
        if ($ticked -contains $a) { $altList.SetItemChecked($i, $true) }
    }
}

function Load-Folder {
    $script:loading = $true
    try {
        $form.Cursor = $cursorWait
        Log "Reading $($paths.SavedVars) ..."
        $logBox.Refresh()
        $readClock = [System.Diagnostics.Stopwatch]::StartNew()
        $script:inventory = Get-FasInventory $paths.SavedVars
        $script:readSeconds = $readClock.Elapsed.TotalSeconds
        $form.Cursor = $cursorNormal
        $saved = $script:choices

        $mainBox.Items.Clear()
        foreach ($a in $script:inventory.Accounts) { [void]$mainBox.Items.Add($a) }
        $main = $null
        if ($saved -and $saved.main) { $main = $saved.main }
        if (-not $main) { $main = Get-FasMainFromAddon $script:inventory }
        if ($main -and $mainBox.Items.Contains($main)) { $mainBox.SelectedItem = $main }
        elseif ($mainBox.Items.Count -gt 0) { $mainBox.SelectedIndex = 0 }

        Fill-Alts
        Fill-Characters
        $baseCheck.Checked = [bool]($saved -and $saved.baseGame)

        $list.BeginUpdate()
        $list.Items.Clear()
        $unticked = @()
        $tickedUnknown = @()
        if ($saved) {
            if ($saved.unticked) { $unticked = @($saved.unticked) }
            if ($saved.tickedUnknown) { $tickedUnknown = @($saved.tickedUnknown) }
        }
        $stripe = $false
        foreach ($f in $script:inventory.Files) {
            $kind = Get-FileKind $f
            $item = New-Object System.Windows.Forms.ListViewItem($f.Sv.Name)
            $text = Get-KindText $kind $f
            if ($f.Sv.Error) { $text = "Left alone: $($f.Sv.Error)" }
            [void]$item.SubItems.Add($text)
            [void]$item.SubItems.Add('')
            $item.Tag = $kind
            $item.UseItemStyleForSubItems = $true
            if ($stripe) { $item.BackColor = $col.Stripe } else { $item.BackColor = $col.Void }
            $stripe = -not $stripe
            switch ($kind) {
                'settings' { $item.ForeColor = $col.Text;  if ($saved) { $item.Checked = -not ($unticked -contains $f.Sv.Name) } else { $item.Checked = ($starterFiles -contains $f.Sv.Name) } }
                'except'   { $item.ForeColor = $col.Text;  if ($saved) { $item.Checked = -not ($unticked -contains $f.Sv.Name) } else { $item.Checked = ($starterFiles -contains $f.Sv.Name) } }
                'unknown'  { $item.ForeColor = $col.Warn;  $item.Checked = ($tickedUnknown -contains $f.Sv.Name) }
                default    { $item.ForeColor = $col.Muted; $item.Checked = $false }
            }
            [void]$list.Items.Add($item)
        }
        $list.EndUpdate()
    } finally {
        $script:loading = $false
        $form.Cursor = $cursorNormal
    }
    Invalidate-Plan
    Log ("Found {0} saved files and {1} accounts." -f $script:inventory.Files.Count, $script:inventory.Accounts.Count)
    # 0.2.9: how long each part took, so a slow start can be found from the log.
    try {
        $sinceStart = ((Get-Date) - (Get-Process -Id $PID).StartTime).TotalSeconds
        Log ("Timing: window up {0:0.0} s after the tool started, reading the files {1:0.0} s, ready {2:0.0} s after start." -f `
            $script:windowSeconds, $script:readSeconds, $sinceStart)
    } catch { }
}

function Save-Choices {
    $unticked = @(); $tickedUnknown = @()
    foreach ($item in $list.Items) {
        $kind = [string]$item.Tag
        if (($kind -eq 'settings' -or $kind -eq 'except') -and -not $item.Checked) { $unticked += $item.Text }
        if ($kind -eq 'unknown' -and $item.Checked) { $tickedUnknown += $item.Text }
    }
    $base = $null
    if ($charBox.SelectedItem) { $base = [string]$charBox.SelectedItem }
    $script:choices = [pscustomobject]@{
        main = [string]$mainBox.SelectedItem; alts = @(Get-TickedAlts); unticked = $unticked
        tickedUnknown = $tickedUnknown; baseGame = $baseCheck.Checked; baseFrom = $base
    }
    if (-not $script:testing) { Save-FasChoices $paths $script:choices }
}

# ---- what the buttons do ----
function Show-PreviewResult([string]$text) {
    [System.Windows.Forms.MessageBox]::Show($text, "Fury's Account Sync - Preview", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
}

function Do-Preview([switch]$Quiet) {
    Invalidate-Plan
    $alts = @(Get-TickedAlts)
    if (-not $mainBox.SelectedItem) { Show-Info "Pick your main account in 'Copy from' first."; return }
    if ($alts.Count -eq 0) { Show-Info "Tick at least one account under 'Copy to these accounts' first."; return }
    $baseFrom = $null
    if ($baseCheck.Checked -and $charBox.SelectedItem) { $baseFrom = [string]$charBox.SelectedItem }
    $files = @(Get-TickedFiles)
    if ($files.Count -eq 0 -and -not $baseFrom) { Show-Info 'Tick at least one addon, or the chat, meters, quest tracker and HUD box.'; return }

    $form.Cursor = $cursorWait
    # Read the folder again so the preview matches the files as they are right now.
    $script:inventory = Get-FasInventory $paths.SavedVars
    $plan = New-FasPlan $script:inventory @{ Main = [string]$mainBox.SelectedItem; Alts = $alts; Files = $files; BaseGameFrom = $baseFrom }
    $form.Cursor = $cursorNormal
    Save-Choices

    $changed = @{}
    foreach ($p in $plan) { $changed[$p.Name] = $p.Changes.Count }
    foreach ($item in $list.Items) {
        if ($changed.ContainsKey($item.Text)) {
            $n = $changed[$item.Text]
            if ($n -eq 1) { $item.SubItems[2].Text = '1 change' } else { $item.SubItems[2].Text = "$n changes" }
        } elseif ($item.Checked) {
            $item.SubItems[2].Text = 'matches'
        }
    }
    if ($plan.Count -eq 0) {
        Log 'Preview: everything ticked already matches the main. Nothing to do.'
        if (-not $Quiet) { Show-PreviewResult "Everything you ticked already matches $([string]$mainBox.SelectedItem). There is nothing to copy." }
        return
    }
    $fileWord = 'files'
    if ($plan.Count -eq 1) { $fileWord = 'file' }
    Log ("Preview: {0} {1} would change for {2}:" -f $plan.Count, $fileWord, ($alts -join ', '))
    foreach ($p in $plan) {
        $shown = @($p.Changes | Select-Object -First 12)
        $more = $p.Changes.Count - $shown.Count
        $text = $shown -join '; '
        if ($more -gt 0) { $text += "; and $more more" }
        Log ("   {0}: {1}" -f $p.Name, $text)
    }
    $script:plan = $plan
    if (-not $Quiet) {
        $acctWord = 'accounts'
        if ($alts.Count -eq 1) { $acctWord = 'account' }
        $lines = @()
        foreach ($p in @($plan | Select-Object -First 18)) {
            $n = $p.Changes.Count
            if ($n -eq 1) { $lines += "    $($p.Name): 1 change" } else { $lines += "    $($p.Name): $n changes" }
        }
        if ($plan.Count -gt 18) { $lines += "    and $($plan.Count - 18) more" }
        $summary = "{0} saved {1} would change for {2} {3}." -f $plan.Count, $fileWord, $alts.Count, $acctWord
        $summary += "`n`nNothing has been changed yet. Press Apply to copy, with a backup first."
        $summary += "`n`n" + ($lines -join "`n")
        $summary += "`n`nThe Will change column shows every file, and the box at the bottom lists the details."
        Show-PreviewResult $summary
    }
}

function Do-Apply {
    if (-not $script:plan) { Show-Info 'Press Preview first. It works out what would change, and Apply then writes exactly that. Ticking or unticking anything after a preview needs a new preview.'; return }
    if (-not (Update-GameStatus)) { Show-Info 'The game is running. Close it completely first, then press Apply again.'; return }
    $answer = [System.Windows.Forms.MessageBox]::Show(
        ("Change {0} saved files for {1}?`n`nWARNING: copying addon settings can break an addon. Check your addons in game afterwards.`n`nThe whole SavedVariables folder is backed up first, and Restore a backup puts it back." -f $script:plan.Count, (@(Get-TickedAlts) -join ', ')),
        "Fury's Account Sync", [System.Windows.Forms.MessageBoxButtons]::OKCancel, [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($answer -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $form.Cursor = $cursorWait
    $result = Invoke-FasPlan $paths $script:plan { param($m) Log $m }
    $form.Cursor = $cursorNormal
    Invalidate-Plan
    if (-not $result.Ok) { Show-Problem $result.Message } else { Log $result.Message }
    if ($result.Ok) {
        [System.Windows.Forms.MessageBox]::Show("Done. Log in on each account to see it.`n`nBackup: $($result.Backup)", "Fury's Account Sync") | Out-Null
    }
    Load-Folder
}

function Do-Restore {
    if (-not (Update-GameStatus)) { Show-Info 'The game is running. Close it completely first, then try again.'; return }
    $backups = @(Get-FasBackups $paths)
    if ($backups.Count -eq 0) { Show-Info 'There are no backups yet. A backup is made every time you press Apply.'; return }
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.InitialDirectory = $paths.Backups
    $dlg.Filter = 'Backups (*.zip)|*.zip'
    $dlg.Title = 'Pick the backup to put back'
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $answer = [System.Windows.Forms.MessageBox]::Show(
        "Put every saved file back the way it was in:`n$([IO.Path]::GetFileName($dlg.FileName))`n`nYour files as they are now are backed up first.",
        "Fury's Account Sync", [System.Windows.Forms.MessageBoxButtons]::OKCancel, [System.Windows.Forms.MessageBoxIcon]::Warning)
    if ($answer -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $form.Cursor = $cursorWait
    $now = New-FasBackup $paths ' before restore' $false   # 0.2.14: removes no older backup
    Log "Backed up the current files to $now"
    try {
        Restore-FasBackup $paths $dlg.FileName
    } catch {
        Log "That backup couldn't be put back ($($_.Exception.Message)). Putting your files back the way they were."
        Restore-FasBackup $paths $now
        throw
    }
    $form.Cursor = $cursorNormal
    Log "Restored $([IO.Path]::GetFileName($dlg.FileName))."
    Load-Folder
}

function Do-RestoreOne {
    if (-not (Update-GameStatus)) { Show-Info 'The game is running. Close it completely first, then try again.'; return }
    if ($list.SelectedItems.Count -eq 0) { Show-Info 'Click the addon in the list first, so its row is highlighted. Then press this button again.'; return }
    $fileName = [string]$list.SelectedItems[0].Text
    $backups = @(Get-FasBackups $paths)
    if ($backups.Count -eq 0) { Show-Info 'There are no backups yet. A backup is made every time you press Apply.'; return }
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.InitialDirectory = $paths.Backups
    $dlg.Filter = 'Backups (*.zip)|*.zip'
    $dlg.Title = "Pick the backup to take $fileName from"
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $answer = [System.Windows.Forms.MessageBox]::Show(
        "Put $fileName back the way it was in:`n$([IO.Path]::GetFileName($dlg.FileName))`n`nThis is that addon's whole saved file, for every account, settings and data. Anything it saved after that backup is lost. Every other addon stays as it is. Your files as they are now are backed up first.",
        "Fury's Account Sync", [System.Windows.Forms.MessageBoxButtons]::OKCancel, [System.Windows.Forms.MessageBoxIcon]::Warning)
    if ($answer -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $form.Cursor = $cursorWait
    $now = New-FasBackup $paths ' before restore' $false   # 0.2.14: removes no older backup
    Log "Backed up the current files to $now"
    $found = Restore-FasBackupFile $paths $dlg.FileName $fileName
    $form.Cursor = $cursorNormal
    if ($found) {
        Log "Restored $fileName from $([IO.Path]::GetFileName($dlg.FileName))."
        Show-Info "$fileName is back the way it was in that backup. Untick it before the next Apply if it should stay that way."
    } else {
        Show-Info "That backup doesn't hold $fileName. Nothing was changed."
    }
    Load-Folder
}

# ---- events ----
$mainBox.Add_SelectedIndexChanged({
    if ($script:loading) { return }
    Guard { Fill-Alts; Fill-Characters; Invalidate-Plan }
})
$altList.Add_ItemCheck({ if (-not $script:loading) { Guard { Invalidate-Plan } } })
$baseCheck.Add_CheckedChanged({ if (-not $script:loading) { Guard { Invalidate-Plan } } })
$charBox.Add_SelectedIndexChanged({ if (-not $script:loading) { Guard { Invalidate-Plan } } })
$list.Add_ItemCheck({
    param($source, $e)
    if ($script:loading) { return }
    try {
        # Data, skipped and unreadable files can't be ticked.
        if (-not (Test-CanTick ([string]$list.Items[$e.Index].Tag))) {
            $e.NewValue = [System.Windows.Forms.CheckState]::Unchecked
            return
        }
        Invalidate-Plan
    } catch {
        $script:problems++
        Log ("Something went wrong: {0}" -f $_.Exception.Message)
    }
})
$btnAllAddons.Add_Click({
    Guard {
        foreach ($item in $list.Items) {
            $k = [string]$item.Tag
            if ($k -eq 'settings' -or $k -eq 'except') { $item.Checked = $true }
        }
    }
})
$btnNoAddons.Add_Click({ Guard { foreach ($item in $list.Items) { $item.Checked = $false } } })
$btnAllAlts.Add_Click({ Guard { for ($i = 0; $i -lt $altList.Items.Count; $i++) { $altList.SetItemChecked($i, $true) } } })
$btnNoAlts.Add_Click({ Guard { for ($i = 0; $i -lt $altList.Items.Count; $i++) { $altList.SetItemChecked($i, $false) } } })
$btnHowTo.Add_Click({ Guard { Show-HowTo } })
$btnRestoreOne.Add_Click({ Guard { Do-RestoreOne } })
$btnPreview.Add_Click({ Guard { Do-Preview } })
$btnApply.Add_Click({ Guard { Do-Apply } })
$btnRestore.Add_Click({ Guard { Do-Restore } })
$btnFolder.Add_Click({
    Guard {
        if (-not (Test-Path -LiteralPath $paths.Backups)) { New-Item -ItemType Directory -Path $paths.Backups | Out-Null }
        Start-Process explorer.exe -ArgumentList ('"' + $paths.Backups + '"')
    }
})

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 3000
$timer.Add_Tick({ Guard { [void](Update-GameStatus) } })
$timer.Start()

# 0.2.6: bring the window to the front when it opens. Windows refuses a plain request from a program
# that started in the background (the tool starts itself again without a console, a few seconds after
# your double-click), and the window could also come up minimized. So, in order:
#   1. the window is set to normal size and restored if it was minimized or hidden;
#   2. it is marked "always on top" for a moment, which Windows always honors for the stacking order;
#   3. it joins the input queue of the window that has the front now, which is what lets it take the front;
#   4. only if that was refused, one tap of the Alt key is sent, which lifts the refusal, and it asks again.
# Every step is tried on its own, so one that fails never stops the window from opening.
# 0.2.8: the Windows calls used below (FuryAS.Win) are built together with the engine, in
# FurysAccountSyncEngine.ps1, which saves a second build step at every start.

function Show-InFront {
    $handle = $form.Handle
    try { $form.WindowState = [System.Windows.Forms.FormWindowState]::Normal } catch { }
    try { [void][FuryAS.Win]::ShowWindow($handle, 9) } catch { }      # 9 = restore
    try { $form.TopMost = $true; $form.BringToFront() } catch { }
    try {
        $front = [FuryAS.Win]::GetForegroundWindow()
        if ($front -ne $handle) {
            $mine = [FuryAS.Win]::GetCurrentThreadId()
            $theirs = [FuryAS.Win]::GetWindowThreadProcessId($front, [IntPtr]::Zero)
            $joined = $false
            if ($theirs -ne 0 -and $theirs -ne $mine) { $joined = [FuryAS.Win]::AttachThreadInput($mine, $theirs, $true) }
            [void][FuryAS.Win]::BringWindowToTop($handle)
            [void][FuryAS.Win]::SetForegroundWindow($handle)
            if ($joined) { [void][FuryAS.Win]::AttachThreadInput($mine, $theirs, $false) }
        }
    } catch { }
    try {
        if ([FuryAS.Win]::GetForegroundWindow() -ne $handle) {
            [FuryAS.Win]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)    # Alt down
            [FuryAS.Win]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)    # Alt up
            [void][FuryAS.Win]::SetForegroundWindow($handle)
        }
    } catch { }
    try { $form.Activate() } catch { }
}

$form.Add_Shown({
    try { $script:windowSeconds = ((Get-Date) - (Get-Process -Id $PID).StartTime).TotalSeconds } catch { $script:windowSeconds = 0 }
    # 0.2.7: first of all the window is made visible (see the note on the fade further down).
    if (-not $script:testing) {
        try {
            for ($step = 1; $step -le 8; $step++) {
                $form.Opacity = $step / 8
                $form.Refresh()
                Start-Sleep -Milliseconds 15
            }
        } catch { }
        $form.Opacity = 1
    }
    Guard {
        $form.Refresh()
        # 0.2.5 / 0.2.6 (Albert: "it still shows up behind my other windows, or maybe minimized"): see
        # Show-InFront above. Once now, and once more half a second later in case Windows was still busy
        # with the window that had the front. Then "always on top" is taken off again.
        if (-not $script:testing) {
            Show-InFront
            $script:frontTimer = New-Object System.Windows.Forms.Timer
            $script:frontTimer.Interval = 500
            $script:frontTimer.Add_Tick({
                try {
                    $script:frontTimer.Stop()
                    if ([FuryAS.Win]::GetForegroundWindow() -ne $form.Handle) { Show-InFront }
                    $form.TopMost = $false
                } catch { try { $form.TopMost = $false } catch { } }
            })
            $script:frontTimer.Start()
        }
        [void](Update-GameStatus)
        Load-Folder
        Log 'Tick the accounts to copy to and the addons to copy, then press Preview.'
        # First start (no remembered choices yet): show the steps once.
        if (-not $script:choices) { Show-HowTo }
    }
})
$form.Add_FormClosing({ $timer.Stop() })

# 0.2.7 (Albert: "there is a long delay, at least 6 seconds before it pops in front"): the window used to
# start fully see-through and fade in on a timer, but that timer could not run until the saved settings
# had been read, so for those seconds the window was there and could not be seen. Now the fade (0.12
# seconds, as in the addon's windows) is done first, in the Shown step above, and the reading comes after.
# The window also starts marked "always on top", so it is in front from the first moment, over a game in
# windowed fullscreen too.
if (-not $script:testing) {
    $form.Opacity = 0
    $form.TopMost = $true
}

# ---- self test: load, preview for the first other account, save a log and a picture, close ----
if ($script:testing) {
    $stopper = New-Object System.Windows.Forms.Timer
    $stopper.Interval = 120000
    $stopper.Add_Tick({ $script:problems++; $script:logLines.Add('SELF TEST: took too long, closing'); $form.Close() })
    $stopper.Start()
    $form.Add_Shown({
        try {
            Guard {
                Log ("SELF TEST: main {0}; {1} other accounts; {2} rows; {3} characters on the main" -f `
                    $mainBox.SelectedItem, $altList.Items.Count, $list.Items.Count, $charBox.Items.Count)
                $byKind = @{}
                foreach ($item in $list.Items) { $k = [string]$item.Tag; $byKind[$k] = 1 + [int]$byKind[$k] }
                Log ('SELF TEST: rows by kind: ' + (($byKind.Keys | Sort-Object | ForEach-Object { "$_=$($byKind[$_])" }) -join ', '))
                $tickedBefore = $list.CheckedItems.Count
                # A file that can't be ticked must stay unticked.
                $locked = $null
                foreach ($item in $list.Items) { if (-not (Test-CanTick ([string]$item.Tag))) { $locked = $item; break } }
                if ($locked) {
                    $locked.Checked = $true
                    if ($locked.Checked) { throw "a file that is never copied ($($locked.Text)) could be ticked" }
                }
                if ($altList.Items.Count -eq 0) { throw 'no other account to try' }
                for ($i = 0; $i -lt $altList.Items.Count; $i++) { $altList.SetItemChecked($i, ($i -eq 0)) }
                if ($charBox.Items.Count -gt 0) { $baseCheck.Checked = $true }
                Do-Preview -Quiet
                $planned = 0
                if ($script:plan) { $planned = @($script:plan).Count }
                Log ("SELF TEST: {0} files ticked; preview for {1}: {2} files would change; Apply ready: {3}" -f `
                    $tickedBefore, $altList.Items[0], $planned, ($planned -gt 0))
                [System.Windows.Forms.Application]::DoEvents()
                if (-not (Test-Path -LiteralPath $SelfTest)) { New-Item -ItemType Directory -Path $SelfTest | Out-Null }
                $bmp = New-Object System.Drawing.Bitmap($form.Width, $form.Height)
                $form.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
                $bmp.Save((Join-Path $SelfTest 'selftest-window.png'), [System.Drawing.Imaging.ImageFormat]::Png)
                $bmp.Dispose()
                Log 'SELF TEST: picture saved'
            }
        } finally {
            $stopper.Stop()
            $script:logLines.Add("SELF TEST: finished with $($script:problems) problems")
            if (Test-Path -LiteralPath $SelfTest) {
                [System.IO.File]::WriteAllLines((Join-Path $SelfTest 'selftest-log.txt'), $script:logLines)
            }
            $form.Close()
        }
    })
}

# Started without a console (-Detached), Windows is told to hide this program's first window. A throwaway
# window takes that, and the Shown step above then shows the real one for certain.
if ($Detached) {
    $first = New-Object System.Windows.Forms.Form
    $first.ShowInTaskbar = $false
    $first.Opacity = 0
    $first.Show()
    $first.Close()
    $first.Dispose()
}
# A screen shorter than the window (a 1366 x 768 laptop): the window takes the screen's height and scrolls.
$screenHeight = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Height
if ($form.Height -gt $screenHeight) {
    $form.AutoScroll = $true
    $barWidth = [System.Windows.Forms.SystemInformation]::VerticalScrollBarWidth
    $form.ClientSize = New-Object System.Drawing.Size((1000 + $barWidth), ($screenHeight - 40))
}
[void]$form.ShowDialog()

if ($script:testing) {
    $script:logLines | ForEach-Object { Write-Output $_ }
    if ($script:problems -gt 0) { exit 1 }
    exit 0
}
