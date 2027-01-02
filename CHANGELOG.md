# RangeShade

## 0.10.2

- **Fixed: totems, buffs and racials turned red when an enemy was far away.** They are used on yourself, so distance doesn't matter: Stoneskin Totem, Stoneform and Find Treasure, for example. Now only spells that need to reach your target turn red.

## 0.10.1

- **Easier to find in the game's addon list:** it now sits under one heading with the other addons, Bizzal's Forever Toolkit.

## 0.10.0

- **New: How to use.** One short page with pictures: what a red button means, melee abilities, what a flash means, and changing how it looks. New players see it once, the first time they open the options. Everyone can open it with **How to use** at the top of the options, or `/rangeshade how`.
- The options window is solid now, so nothing shows through from behind.
- **Your controller's own button names everywhere:** PlayStation and Nintendo controllers get their own button names in RangeShade's texts.
- New file: needs a full restart of the game (not just /reload).

## 0.9.0

- **Out-of-range buttons get a small mark too:** a white circle with a slash in the top left corner, so you don't have to tell by the red alone. It works on the controller's round buttons and the normal bars, and stays clear of item counts, macro names and keys. On from the start; turn it off in the options or with `/rangeshade mark`.
- American spelling throughout.
- New file: needs a full restart of the game (not just /reload).

## 0.8.0

- **With a controller, a line under the window says what each button does right now,** and changes as you move. The pictures match your controller: Cross and Circle on PlayStation, A and B on Xbox, Nintendo's own letters. They only show while the game's controller cursor is on the window.
- New file: needs a full restart of the game (not just /reload).

## 0.7.4

- **B, A, X and Y no longer stop working after you close a window by touching the screen.** Back on the controller, the closed window still held them.

## 0.7.3

- Less lag on a handheld: switching between the trackpad or screen and the controller no longer looks through every frame of the game's interface each time (a short stall on every switch). It now looks once for controller on and once for off.

## 0.7.2

- The minimap button's tooltip goes away when you press the button, so it no longer covers the window it opens (seen with a controller).

## 0.7.1

- With a controller, B closes the loot window again while one of RangeShade's windows is open (it used to close RangeShade's window and leave the loot up).
- Under the hood: the shared controller files (PadClose.lua, DPad.lua) are now the same in every addon of the suite.
- Under the hood: README refreshed: it covers the controller layout's and other bar addons' buttons too (not just eight bars), the options table lists every row (glow, minimap button, red border), and "More from this author" is up to date.
- Under the hood: when something inside the addon goes wrong, the error log keeps every answer the code was giving back (a function returning a gap, like 1, nil, 3, lost the 3).

## 0.7.0

- **"Show me the flash" in the options:** a button under the flash setting that flashes every button on screen now, so you can see what it looks like (the same as `/rangeshade flash test`). It says in chat how many it flashed.
- **Picking up a controller finds its buttons:** RangeShade looks for action buttons again a moment after you switch between controller and mouse, so the controller layout's round buttons are shaded without a reload or `/rangeshade find`.
- **Less work when there's nothing to shade:** with no target, or shading off, the ten-a-second check now stops at once.

## 0.6.5

- **Clearer melee setting:** it now says melee buttons are shaded out of fights only. In a fight the game won't tell addons how far away your target is, so every melee button turning normal at the pull is expected, not a fault.

## 0.6.4

- **Its page in the game's Options > AddOns is back:** the game refused to place the page's button (an error at every login), so the page wasn't listed. Fixed.

## 0.6.3

- **The controller cursor does less in the background:** it only looks the window over while a controller is in use, and once a second (not four times) while it stays on one button.
- **The shared controller fixes the other addons got on 4 Dec:** the game's yellow pointer is put away if it stays on screen after a window closes.

## 0.6.2

- **No more "Interface action failed" at the start of a fight.** The game refuses addons the melee distance check in a fight, and RangeShade used to find that out by trying once each session. It now doesn't ask in fights at all, so melee buttons are shaded only out of fights. Ranged buttons are shaded as before.
- Less work ten times a second while melee shading is on, and errors from other addons cost less.

## 0.6.1

- **The button on the game's Settings page closes that window cleanly.** It now presses the Settings window's own Close button, as you would, instead of closing it from the addon. Closing it from an addon could leave the controller stuck afterwards.

## 0.6.0

- **The controller's D-pad moves through the window:** A presses, B closes, and the cursor goes where you look: Up and Down keep to the same column, Left and Right to the same row, and back the way you came returns you.

## 0.5.2

- **Every failure goes in the error log:** when a part of RangeShade runs into trouble and carries on (the ones it used to catch quietly), that's now noted in the error log too, with which part it was, as well as Lua errors. `/rangeshade errors` shows them; with your saved data shared, they can be read from either device.

## 0.5.1

- **The options window fits its text:** it's now as wide as its longest line needs, so on a handheld (or with bigger text) lines like "Melee abilities too (clears at about 10 yards)" no longer run past its edge.

## 0.5.0

- **Found a bug? Copy it:** when RangeShade hits a Lua error it now notes it (the last 25, repeats counted rather than repeated) and says so in chat once. `/rangeshade errors` lists them, `/rangeshade errors copy` opens them ready to copy into a comment on CurseForge or an issue on GitHub, and `/rangeshade errors clear` empties the log. The game's own error handling is unchanged.

## 0.4.0

- **Melee shading no longer switches itself off for good.** Where the game won't let addons measure melee distance in a fight, melee buttons are now shaded only out of fights (one chat line says so); before, one refusal turned melee shading off for the whole session. Ranged buttons are shaded as usual.
- **Lighter on the game:** whether the target is beyond melee reach is worked out once per update instead of once per button, and which buttons hold melee attacks is remembered until your bars change. This matters more now that RangeShade watches the controller layout's buttons too.
- **Optional red border** around out-of-range buttons, easier to see on a small screen: in the options or `/rangeshade border`. Off by default.
- Listed in the game's own Options > AddOns. Key bindings to open the options and to switch shading on or off. The options window remembers where you put it. A one-time line on first login says what RangeShade does.
- Works with action bar addons whose buttons hold an action the standard way (Bartender, Dominos, ElvUI and similar), as well as the controller layout.

## 0.3.3

- **A minimap button:** click it for the options, drag it around the minimap's rim to move it, and hover it to see what's on. Hide it in the options or with `/rangeshade button`.

## 0.3.2

- **A ready ability keeps glowing until you use it,** in case you missed the flash: a soft, slow pulse over the button. It pauses for the moment of the global cooldown after each cast (the ability can't be used then anyway) and comes straight back; it stops when you use that ability or the fight ends. Switch it off with `/rangeshade glow` or in the options.

## 0.3.1

- **Works on the controller layout's buttons too.** RangeShade used to look only at the standard action bars by name, so the round buttons of the game's controller layout (and other bar addons' buttons) were neither shaded nor flashed. It now finds any button that holds an action.
- `/rangeshade find` says how many buttons it is watching; `/rangeshade flash test` flashes every button on screen at once so you can see the flash; `/rangeshade debug` now also counts cooldowns seen.

## 0.3.0

- **Flashes a button when its ability is ready again:** when an ability comes off cooldown, its button gives two quick bright pulses, so you see it's ready without watching the swirl. In fights only by default; switch it to always or off in the options or with `/rangeshade flash`.
- The short global cooldown every spell shares never flashes, only real cooldowns (two seconds or more). This works even where the game hides cooldown lengths from addons in a fight: RangeShade times the swirl itself.
- Pairs well with the game's own "Show Numbers for Cooldowns" (Options > Action Bars), which counts the seconds down on the swirl.

## 0.2.4

- **Controller:** when a fight starts, B goes straight back to its usual job, even with a RangeShade window open (it used to stay on closing the window until the fight ended). It closes the window again once the fight is over.

## 0.2.3

- **Controller:** the B button now closes RangeShade's window, like the X and Escape. While one is open, B closes it; once it is closed, B does whatever you have it set to again.

## 0.2.2

- First release on CurseForge. No changes to how the addon works.

## 0.2.1

- Fixed an error on every check ("bad argument #2 to IsHarmfulAction") that 0.2.0 raised in game and that stopped all shading.
- If the melee check ever hits a problem again, it switches itself off with one message; ordinary range shading carries on.

## 0.2.0

- Melee abilities are now shaded too, using a separate distance check, because the game reports them as in range at any distance. Can be turned off.
- `/rangeshade debug` lists what the game reports for each button.

## 0.1.0

- First version: shades action buttons red while their action cannot reach the target.
