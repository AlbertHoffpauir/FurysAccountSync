# Fury's Account Sync

**AI disclosure:** This addon's code was written with the assistance of an AI coding assistant (Claude by Anthropic), working from my designs and instructions. I test every release in game on my own accounts before it goes up, and I maintain it. Please report any problem in the comments on ESOUI or in the issues here.

> **New:** [Fury's Command Center](https://www.esoui.com/downloads/info5131.html) is out (optional): a small strip of live counts from all your Fury addons (applications, bank alerts, writs, bag space and more), and one window with a card for each. In Minion, search for Fury's Command Center. Fury's Addons Menu is retired: you can uninstall it.

An Elder Scrolls Online addon for people who play more than one account on the same PC. Set up your main account the way you like it, and your other accounts copy it: game settings, keybinds, chat look, addon settings and window positions, plus character builds you can load onto any character on any account. Everything starts turned off, and nothing changes on an account until you turn it on there.

## Downloads

- **The addon:** get it from [ESOUI](https://www.esoui.com/downloads/info5106-FurysAccountSync.html) or Minion. The same files are in [`FurysAccountSync/`](FurysAccountSync/) here, and as [FurysAccountSync-1.0.1.zip](https://github.com/AlbertHoffpauir/FurysAccountSync/raw/main/downloads/FurysAccountSync-1.0.1.zip). It needs LibAddonMenu-2.0, free on ESOUI and in Minion. [Fury's Command Center](https://www.esoui.com/downloads/info5131.html) is optional (tiles and a card).
- **Windows tool** (optional): copies addon settings and the base game's window positions with the game closed, for every addon in the folder, with a full backup first. Copying addon settings can break an addon, so only a small set of well-known addons is ticked to begin with. **[Download FurysAccountSync-WindowsTool-0.2.2.zip](https://github.com/AlbertHoffpauir/FurysAccountSync/raw/main/downloads/FurysAccountSync-WindowsTool-0.2.2.zip)**, unzip it anywhere and double-click `Fury's Account Sync.cmd`.

The tool is made of plain-text scripts (batch and PowerShell) you can open in Notepad. It only reads and writes the addon saved data files in `Documents\Elder Scrolls Online\live\SavedVariables`, keeps its backups and choices next to that folder, and never connects to the internet. It is a separate download because ESOUI addon zips may only hold addon files.

## What copies what

| | In game (the addon) | Windows tool |
|---|---|---|
| Game settings, keybinds, chat colors | Yes | No (the game keeps these on its server) |
| Addon settings | Yes, for ticked addons that are turned on for the account | Yes, for every ticked addon in the folder |
| Chat window, meters and quest tracker positions | Yes | Yes |
| Character builds (skill bars, champion stars, quickslots, gear) | Yes | No |
| Addon data (inventories, knowledge, history, logs) | Never | Never |

## Repository layout

| Folder | What |
|---|---|
| `FurysAccountSync/` | The addon, exactly as it goes into `Documents\Elder Scrolls Online\live\AddOns`. See its [README](FurysAccountSync/README.md) and [CHANGELOG](FurysAccountSync/CHANGELOG.md). |
| `WindowsTool/` | The Windows tool (`Fury's Account Sync.cmd`). See its [README](WindowsTool/README.txt). |
| `downloads/` | Ready-made zips of both for each release. |
| `docs/` | The ESOUI page description. |

## More from Fury

- [Fury's Command Center](https://www.esoui.com/downloads/info5131.html): a small strip of live counts from all your Fury addons (applications, bank alerts, writs, bag space and more), and one window with a card for each.
- [Fury's Guild Toolset](https://www.esoui.com/downloads/info5063.html): an officer's toolkit: bank alerts, member and inactivity reports, trader week totals, raffles, event sign-ups and recruiting.
- [Fury's Character Tracker](https://www.esoui.com/downloads/info5078.html): every character on one board: skill lines, crafting, research, daily writs, wallet and gear.
- [Fury's Inventory Ledger](https://www.esoui.com/downloads/info5099.html): every item you own in one list, across all your characters, the bank and your houses, with export to Excel.
- [Fury's Quality of Life](https://www.esoui.com/downloads/info5115.html): small comforts for everyday play: Select all when you deconstruct, a fishing bite alert with the right bait, a queue alert and a lock for everything you wear.

All free on ESOUI and in Minion.

## Credits

- Settings page uses **LibAddonMenu-2.0** by Seerah and sirinsidiator.
- Game API details from the ESOUI wiki and ZeniMax's ESO UI source code.
- Account Sync is built from the idea of **Synced Account Settings** by Jodynn, kept alive by Masteroshi430. The code is my own; thank you for the idea.
- **Wizard's Wardrobe** by STUDLETON, ownedbynico and JN_Slevin showed which game functions do the job.

License: free to use and share for noncommercial purposes under the [PolyForm Noncommercial License 1.0.0](LICENSE). Selling it, or any other commercial use, needs a separate license from me: open an issue here on GitHub or send me a private message on ESOUI.
