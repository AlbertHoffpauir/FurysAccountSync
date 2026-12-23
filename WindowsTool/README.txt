Fury's Account Sync - Windows tool
==================================

AI disclosure: This tool's code was written with the assistance of an AI coding assistant (Claude by
Anthropic), working from my designs and instructions. I test every release on my own accounts before it
goes up, and I maintain it. Please report any problem in the comments on ESOUI or on GitHub.

WARNING
-------
Copying addon settings can break an addon. Some addons keep things that belong to one account or one
character in with their settings. Copy with care: untick anything you are unsure about, check your addons
in game afterwards, and use "Restore a backup..." if one misbehaves.

What it does
------------
Makes your other ESO accounts on this PC match your main one:
  - every addon's settings and window positions (Bandits, Perfect Pixel, pChat, Combat Alerts and so on)
  - optionally, the base game's chat window place and size, and the quest tracker and meter positions,
    copied from one of your main's characters to every character on the other accounts and to the main
    account's other characters, plus where
    the HUD windows sit that you moved with the game's own HUD editor (kept once per account)

Game settings, keybinds and chat colors are copied in game by the Fury's Account Sync addon. The addon can
also copy addon settings in game, for addons that are turned on for the account. This tool covers every
addon in the folder, turned on or not, and makes a full backup first.
Graphics and sound are already the same for every account on one PC.

Version 0.2.15

Where to put it
---------------
Keep this folder anywhere you like: the Desktop, Documents, or a tools folder. It finds your Elder Scrolls
Online folder by itself. Keep the five files together. If you keep it inside the AddOns folder, an addon
manager such as Minion may remove it when it updates the addon.

How to use it
-------------
1. Play on your main account until everything looks right, then close the game completely.
2. Double-click "Fury's Account Sync.cmd".
   The first time, a message lists these steps. "How it works" shows it again.
3. Pick your main account, tick the accounts to copy to, and check the addon list.
4. Press Preview. It lists exactly what would change. Nothing is written yet.
5. Press Apply. It backs up the whole SavedVariables folder first, then writes the changes.
6. Log in on each account.

Undo: press "Restore a backup..." and pick a backup. Your current files are backed up before it restores.
Undo for one addon: click the addon in the list, then press "Restore the selected addon from a backup...".
The first time, only a small set of well-known addons is ticked. Tick more a few at a time.

What it never does
------------------
  - It never runs while the game is running.
  - It never copies addon data: inventories, character knowledge, guild history, sales, fight logs,
    maps, catalogues and the like. Each known addon has a rule. Addons it doesn't know are left alone
    unless you tick them.
  - It never changes your main account's addon settings. The "Chat, meters, quest tracker, HUD" box,
    if ticked, also sets the main account's other characters.
  - It never connects to the internet.

Files it reads and writes
-------------------------
  - Reads and writes:  Documents\Elder Scrolls Online\live\SavedVariables\*.lua
    On the EU megaserver the folder is liveeu instead of live. If you have both, the tool uses the
    one you played last and says which in its first line. To pick by hand, start it with
        "Fury's Account Sync.cmd" -Live "<the live or liveeu folder>"
    The EU folder has its own backups (Fury's Account Sync Backups EU) and its own choices.
  - Writes backups to: Documents\Elder Scrolls Online\Fury's Account Sync Backups\ (keeps the newest 10 and the very first)
  - Remembers your choices in: Documents\Elder Scrolls Online\Fury's Account Sync choices.json
  - Keeps its helper code, built once, in: %LOCALAPPDATA%\FurysAccountSync\ (one small .dll; safe to delete)

A file is only changed if the tool can read it and write it back byte for byte. Every changed file is read
back and checked; if anything doesn't check out, every file is put back from the backup.

The .cmd and .ps1 files are plain text you can open in Notepad. They only run when you start them.

If something goes wrong
----------------------
Anything that fails is shown in a message and written in the box at the bottom of the window. The same
lines are kept in FurysAccountSync-log.txt next to the tool. To send a report, run
    "Fury's Account Sync.cmd" -SelfTest "%USERPROFILE%\Desktop\FAS-check"
It opens the window, runs a preview for the first other account, saves a log and a picture of the window
into that folder, and closes. It never changes a saved file.

If the window can't start at all, a message says why, and the black window stays open so you can read it.
To keep the black window showing all the time, run
    "Fury's Account Sync.cmd" -KeepConsole

Changes
-------
0.2.15 Server picker: when this PC has saved files for both megaservers, a "Server: NA / EU" box
       sits at the top. The tool opens on the server you played last; picking the other one opens
       the tool again on that server.
0.2.14 EU megaserver: the tool finds the liveeu folder. It only looked in live, so EU players got
       "Can't find" and players on both servers always got their NA files. Each server has its own
       backups now.
       Restore: the backup made right before a restore no longer removes an older backup. With a full
       set it could delete the very backup you had picked.
       Texts: the tool said in four places that the main account is never changed. Since 0.2.10 the
       "Chat, meters, quest tracker, HUD" box also sets the main account's other characters; the
       texts say so now.
0.2.13 While writing a file, the tool's short-lived working copy has its own unique name and is always
       removed, so no leftover .fas-new file stays in the SavedVariables folder.
0.2.12 The window follows the addon's Theme box: Fury's theme (as before) or ESO theme (the game's own
       colors). Change it in game in Account Sync settings > Theme, then start the tool again.
0.2.11 Knows the minimap addon (VotansMiniMap): its place, size and look can be copied like other addon
       settings. Tick it in the addon list.
0.2.10 The "Chat, meters, quest tracker, HUD" box now also gives the main account's other characters
       the chosen character's chat window place and size, frame rate and ping meter and quest tracker.
       Before, only the other accounts got them.
0.2.9  Starts faster from the second start on. The tool's helper code was built again at every start,
       which took a second or more; it is now built once and kept in
       %LOCALAPPDATA%\FurysAccountSync. Looking through the saved files for your accounts is faster too.
       The log now says how long each part of the start took ("Timing: ...").
0.2.8  Starts faster. Your saved files are read all at once, one per processor core, instead of one
       after another, and the tool builds its helper code in one step instead of two.
0.2.7  The window shows at once. It used to stay invisible for several seconds while it read your saved
       settings, which looked like it had opened behind your other windows. It now also opens in front
       of a game running in windowed fullscreen.
0.2.6  The window really opens in front of your other windows now, at normal size. 0.2.5 was not enough:
       it could still come up behind them or minimized, so you had to click it on the taskbar.
0.2.4  A new look to match the addon, same colors: the buttons light up under the mouse and Apply is the
       violet main button, hover tips are drawn in the Fury Night colors, the window fades in when it
       opens, and the addon's icon sits in front of the title (the new file FurysAccountSync.png).
       What it copies has not changed.
0.2.3  Fury's own addons are never copied, whatever their saved file is called: any saved-data name
       that starts with "Fury" counts as data. Before, only the ones on the built-in list were left alone.
0.2.2  The base game box also copies HUD positions: where you moved the HUD windows with the game's own
       HUD editor (action bar, health bars, buffs, group frames and the like). The game keeps them once
       per account. The box is now called "Chat, meters, quest tracker, HUD".
       Auto Loot and the other game settings are not in any file (the game keeps them on its server), so
       the in-game addon copies them. Addon 0.6.9 makes sure they are saved.
       It also finds the main account in addon 0.6.9 and later, which keep their settings the standard way.
0.2.1  HarvestMap's settings are copied (which pins show, filters, sizes and colors). It keeps them in
       its own layout, so before this it was listed as data. It needs "account-wide settings" turned
       on in HarvestMap on the main. The gathered pin locations are not touched.
0.2.0  Copy with care, a few addons at a time. On the first start only a small set of well-known addons
       is ticked. "Restore the selected addon from a backup..." puts one addon's saved file back and
       leaves every other addon alone. The first backup ever made is never deleted: it is the only copy
       of your files from before the tool changed anything. (The newest 10 are still kept as well.)
0.1.12 A clear warning in the window, in "How it works" and before Apply: copying addon settings can
       break an addon.
0.1.11 Urich's Skill Point Finder is never copied. Copying its settings stopped it from working.
0.1.10 Easier first use. The first start shows the steps, and "How it works" shows them again. Hints
       such as "tick an account first" or "close the game first" open as a message instead of only
       appearing in the box at the bottom. Apply can always be pressed and says when a preview is
       needed first. "Tick all" and "Tick none" under the account list. On a screen shorter than the
       window, the window fits the screen and scrolls. The log file keeps its newest 500 lines once it
       passes 200 KB.
0.1.9  Preview now opens a summary of what would change.
0.1.8  Reads the saved files the game now writes without spaces or line breaks. Before, those showed
       as "layout is unusual" and the character list was empty.
0.1.7  Fixes 0.1.6, where the tool started but its window stayed hidden.
0.1.6  No black window any more: the launcher starts the tool without a console and closes at once,
       so nothing is left on the desktop when the tool closes. (0.1.4 and 0.1.5 could leave a minimized
       black window behind.)
0.1.5  Apply works. (Up to 0.1.4 it stopped right after making the backup and wrote nothing.) A problem
       is shown in a message, not only in the box at the bottom. Everything in that box is also kept in
       FurysAccountSync-log.txt next to the tool. The base game box is named for what it copies: the
       chat window, meters and quest tracker. Chat tabs are kept by the game's server, not in a file,
       so this tool can't copy them.
0.1.3  The window stays open. (0.1.2 closed by itself after a few seconds because it started in its
       troubleshooting mode.) Preview and Apply now include the ticked addons for every ticked account,
       not only the chat tabs and window positions. The title bar shows the version. A problem at start
       is shown instead of the window just closing.
0.1.2  Knows the same addons as the in-game addon.

Not covered yet
---------------
  - Addon settings that an addon saves per character (only account-wide settings are copied).
  - Which addons are turned on.
