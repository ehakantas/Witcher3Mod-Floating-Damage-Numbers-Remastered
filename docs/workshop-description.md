# Workshop description draft (English, Steam BBCode)

Status notes for the author (not part of the description):
- Confirmed in-game by the user: damage detection and classification, colours/size/position of the numbers.
- NOT yet confirmed in-game: DoT per-second totals, the 12-number cap under heavy combat, behaviour with the HUD option "NPCChatter" off. The text below avoids promising the NPCChatter case; re-check these before publishing.
- Version, idSpace and workshop id are placeholders to fill in at publish time.

---

[h1]Floating Damage Numbers [Remastered][/h1]
by Birdplane

Shows the damage Geralt deals to enemies as a number above them, RPG style. The numbers float up and fade, and each damage type has its own colour.

[h2]What it does[/h2]
[list]
[*] Shows [b]only damage Geralt deals[/b]. Damage Geralt receives never shows a number.
[*] Only hostile enemies get numbers. Friendly and neutral NPCs and Geralt himself do not.
[*] Critical hits are shown [b]larger[/b] than normal hits.
[*] Damage over time (poison, bleeding, burning) is accumulated and shown as a total about once per second, per enemy and per effect type, instead of a flood of tiny numbers.
[*] Numbers float upward and disappear after about a second. At most 12 numbers are on screen at once; the oldest is removed first.
[*] Nothing is shown during dialogues, cutscenes and fades.
[/list]

[h2]Colours[/h2]
[list]
[*] Normal hit: light grey (#E3DEDE)
[*] Critical hit: yellow (#E6E033), larger
[*] Aard: light blue (#88CBEC)
[*] Igni: orange (#F65713)
[*] Yrden: purple (#9139D0)
[*] Quen: gold (#F0CB75)
[*] Bomb: dark red (#C70505)
[*] Crossbow bolt: white (#FFFFFF)
[*] Poison: green (#46C846)
[*] Bleeding: red (#D32727)
[*] Burning: orange (#F65713)
[*] Other damage over time (for example acid): light green (#99FF99)
[/list]

[h2]Installation[/h2]
Subscribe on the Workshop, or copy the mod folder into [code]The Witcher 3\Mods\[/code]. Nothing else is required: no input.xml or input.settings edits, no menu entries.

[h2]Compatibility[/h2]
[list]
[*] Written for The Witcher 3: Wild Hunt Remastered, patch 5.01 (PC).
[*] Changes no vanilla script files. It extends two game functions with wrappers: [code]W3DamageManager.ProcessAction[/code] (to read finished damage) and [code]CR4HudModuleOneliners.OnTick[/code] (to position and expire its numbers). Other mods that replace those functions outright may conflict.
[*] The numbers are drawn with the game's own NPC oneliner text, using IDs 880000-880099.
[*] The game's built-in damage text on the locked target (the "critical hit texts" HUD option) is left untouched, so you may see both on the target you are locked on to. Turn that option off in Options > Video > HUD elements if you prefer only this mod's numbers.
[/list]

[h2]Known limitations[/h2]
[list]
[*] There is no settings menu in this version. Colours, size and timing are fixed.
[*] The numbers are 2D HUD text placed on the enemy's screen position: they do not shrink with distance and are not hidden by walls.
[*] Numbers fade after about a second and are removed at 12 on screen, so very fast combat shows only the most recent hits.
[*] The numbers are only drawn for enemies within the game's NPC oneliner range (about 45 metres).
[/list]

[h2]Uninstall[/h2]
Unsubscribe (or delete the mod folder from [code]Mods\[/code]). The mod stores nothing in your save file.
