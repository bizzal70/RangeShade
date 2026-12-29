# RangeShade

Shades action bar buttons red when your target is out of range. An addon for World of Warcraft: Forever (client 1.60.x).

**Flashes buttons when they're ready again:** when an ability comes off cooldown, its button gives two quick bright pulses, so you see it's ready without watching the swirl. In fights only by default (`/rangeshade flash` cycles: in fights, always, off). After the flash, the button keeps a soft glow until you use the ability (`/rangeshade glow` turns that off). The short global cooldown never flashes. Pairs well with the game's own "Show Numbers for Cooldowns" (Options > Action Bars).

## What it does

When an ability cannot reach your target, World of Warcraft only turns the small keybind text on its button red. RangeShade tints the whole icon red and puts a small mark on it (a white circle with a slash), so it is obvious at a glance, also if you can't easily tell red from green.

It covers the game's eight standard action bars, the controller layout's round buttons, and the buttons of other action bar addons. If a button is never shaded, `/rangeshade find` looks for buttons again and says how many it watches. When a button is back in range it gets the game's normal color back, including the blue out-of-mana tint and the gray unusable one.

## Options

New here? **How to use**, at the top of the options (or `/rangeshade how`), is one short page with the few things to know. It shows by itself the first time a new player opens the options.

Type `/rangeshade` (or `/rshade`) to open the options, or use the addon's entry in the minimap's addon list.

| Setting | What it does | Command |
|---|---|---|
| Shade out-of-range buttons red | Turns the addon on or off | `/rangeshade on`, `off`, `toggle` |
| Melee abilities too, out of fights | Also shades melee attacks (see below) | `/rangeshade melee` |
| Shading | Strong or soft red | `/rangeshade strong`, `soft` |
| Flash when ready | In fights, always, or off | `/rangeshade flash` |
| Show me the flash | Flashes every button on screen now, to see what it looks like | `/rangeshade flash test` |
| Keep glowing until the ability is used | After the flash, a soft glow stays on the button until you use it | `/rangeshade glow` |
| Show the minimap button | Shows or hides the minimap button | `/rangeshade button` |
| A small mark on them too, not just the color | A white circle with a slash in the corner of shaded buttons, on unless you turn it off | `/rangeshade mark` |
| Red border around them too | A red border on shaded buttons as well, easier to see on a small screen | `/rangeshade border` |

## Melee abilities

On the Forever client the game reports melee abilities as "in range" however far away the target is, so RangeShade measures the distance for those itself. The shortest distance the game will measure for an addon is about 10 yards, so a melee button clears a little before you are actually close enough to hit. The game doesn't let addons measure distance in a fight, so melee buttons are shaded only out of fights (when you're picking your next target); ranged ones are shaded in fights too.

## Known limits

- The pet bar and stance bar are not covered.
- During combat the game restricts what addons may read. Where it will not report range, a button is left unshaded.
- `/rangeshade debug` lists what the game reports for each button, which helps explain why one is or is not shaded.

## Controller

With the game's controller menus on, a line under the window says what each button does right now, with pictures that match your controller (Xbox, PlayStation or Nintendo). This page uses the Xbox names: on a PlayStation controller A is Cross, B is Circle, X is Square and Y is Triangle, and on a Nintendo one A and B, and X and Y, are the other way around.

With a game controller, the **B** button closes the RangeShade options, like the X and Escape do. While a window is open, B closes it; once it is closed, B goes back to whatever you have it set to. When a fight starts, B goes straight back to its usual job, even with the window open.

## Found a bug?

If something goes wrong, RangeShade notes the Lua error and says so in chat once. Type `/rangeshade errors` to see what it noted, or `/rangeshade errors copy` to open it ready to copy (Ctrl+C), then paste it into a comment on the addon's CurseForge page or an [issue on GitHub](https://github.com/bizzal70/RangeShade/issues). Read it first: it can name items or characters. `/rangeshade errors clear` empties the log.

## More from this author

Other small addons for World of Warcraft: Forever, all free:

- **[Bizzal's Forever Toolkit](https://www.curseforge.com/wow/addons/bizzals-forever-toolkit)** installs all of these at once with the CurseForge app, and shows in one window which you have, what each adds to the others, and when one needs updating.
- **[MailMate Forever](https://www.curseforge.com/wow/addons/mailmate-forever)** gives you a clean mail window: take everything in a press, and send to your own characters in a press.
- **[BagMate](https://www.curseforge.com/wow/addons/bagmate)** gives you a clean bank window and clean bags: move things in a press, put materials in all at once, and see what each of your characters keeps. Gear your SecondOpinion plan wants gets its own group.
- **[GatherLog](https://www.curseforge.com/wow/addons/gatherlog)** remembers ore, herbs, fishing pools, skinning spots, chests and rares across all your characters, and guides you back to the best spots.
- **[MouseTip](https://www.curseforge.com/wow/addons/mousetip)** shows tooltips at your mouse cursor, or in a corner of the screen when you use a controller.
- **[JunkMate](https://www.curseforge.com/wow/addons/junkmate)** sells junk and repairs at vendors, makes room for loot when your bags are full, and tidies your bank.
- **[AltGlance](https://www.curseforge.com/wow/addons/altglance)** shows all your characters at a glance: level, gold, rested and where you left them, with a profession planner that says what to send to whom.
- **[SwiftQuest](https://www.curseforge.com/wow/addons/swiftquest)** accepts quests and hands them in as soon as you talk to the quest giver, without ever choosing a reward for you, and points out which reward is an upgrade.
- **[SessionRecap](https://www.curseforge.com/wow/addons/sessionrecap)** keeps a running tally of your play session: gold, experience per hour, quests, gathering and loot.
- **[MacroKit](https://www.curseforge.com/wow/addons/macrokit)** adds ready-made macros for your class and spec, for all nine classes, and never overwrites your own.
- **[ZoomPad](https://www.curseforge.com/wow/addons/zoompad)** puts big + and - buttons on screen that zoom the camera, made for handheld touchscreens like the Legion Go and Steam Deck.
- **[GamepadMacros](https://www.curseforge.com/wow/addons/gamepadmacros)** adds ready-made macros for controller players, on a PC or a handheld like the Legion Go or Steam Deck: heal yourself, use a quest item, eat and drink, save and wear gear, leave a group, emotes.
- **[FDR - Flight Data Recorder](https://www.curseforge.com/wow/addons/fdr-flight-data-recorder)** times every flight-master flight and counts your next one down to landing.
- **[AuctionMate](https://www.curseforge.com/wow/addons/auctionmate)** gives you a clean auction house window: what to price things at, shopping lists, and which of your auctions are undercut. With SecondOpinion, its Upgrades tab shows the gear for sale that your AI picked.
- **[TalentMate](https://www.curseforge.com/wow/addons/talentmate)** picks a leveling talent build for your class and the tree you want, from Forever community guides, and says which talent to take with each new point, and why.
- **[SecondOpinion](https://www.curseforge.com/wow/addons/secondopinion)** records your fights, shows what to fix first with the evidence, and writes a report your own AI (Claude, ChatGPT, any chat) can coach you from. Its plan picks your gear: first at the auction house with AuctionMate, and grouped first in your bags with BagMate.
- **[CooldownMate](https://www.curseforge.com/wow/addons/cooldownmate)** shows only your abilities on cooldown, in one bar you can drag anywhere, with a countdown, and your missing buffs above it. It works with macros and in fights.

## Installing

Copy this folder into `World of Warcraft\_forever_\Interface\AddOns\` as `RangeShade`, restart the game, and enable RangeShade on the character select screen.

## Developing

- `tools\Link-Addon.ps1` links this folder into the game's AddOns folder, so edits are live after `/reload`.
- `python tests/run.py` runs the tests (`pip install lupa` once). They run the addon in real Lua 5.1 against a fake of the game's API.
- `tools\Publish.ps1 -Message "..."` runs the tests and pushes to GitHub. GitHub runs the tests again on every push.

## Releasing

`tools\Publish.ps1 -Message "Release x.y.z" -Tag vx.y.z` publishes and tags. The tag makes GitHub package the addon and attach the zip to a GitHub release.

To also upload to CurseForge and Wago, two things are needed once:

1. Create the project on each site, then add its ID to `RangeShade.toc`:
   `## X-Curse-Project-ID: 123456` and `## X-Wago-ID: abc123`.
2. Create an upload token on each site and add it to this repository's secrets (Settings, Secrets and variables, Actions) as `CF_API_KEY` and `WAGO_API_TOKEN`.

Before each release: raise `## Version:` in `RangeShade.toc` and add the version to `CHANGELOG.md`.

## License

MIT. See `LICENSE`.
