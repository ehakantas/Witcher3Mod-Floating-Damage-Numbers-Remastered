# Floating Damage Numbers [Remastered]

A mod for The Witcher 3: Wild Hunt Remastered (PC, patch 5.01).

Shows the damage Geralt deals to enemies as a floating number above them. Damage Geralt receives is never shown. All code is written from scratch and does not use or depend on any other mod's code or assets.

## What it does today

- Only damage dealt by Geralt (or by an effect he applied) to a hostile enemy is shown. The filter is a hard check in code (`DMN_IsOurDamage`).
- Numbers float up for about 1.2 s. At most 12 are on screen; the oldest is removed first.
- Critical hits are drawn 10 font units larger.
- Damage over time (bleeding, burning, poison, other) is accumulated per enemy and per effect type and shown as whole points about once per second.
- Nothing is shown during dialogues, cutscenes and fades.
- Colours: normal `#E3DEDE`, critical `#E6E033`, Aard `#88CBEC`, Igni `#F65713`, Yrden `#9139D0`, Quen `#F0CB75`, bomb `#C70505`, crossbow `#FFFFFF`, poison `#46C846`, bleeding `#D32727`, burning `#F65713`, other DoT `#99FF99`.
- No settings menu and no key bindings in this version; all values are constants at the top of `dmn_display.ws`.

## How it works

| File | Purpose |
|---|---|
| `workspace/scripts/local/dmn_core.ws` | `@wrapMethod(W3DamageManager) ProcessAction`: filters and classifies finished damage (source: `damageManager.ws`, `baseAction.ws`, `effectTypes.ws`) |
| `workspace/scripts/local/dmn_display.ws` | Shows numbers through the vanilla Oneliners HUD module (`hudModuleOneliners.ws`), `@wrapMethod(CR4HudModuleOneliners) OnTick` for float-up and expiry; DoT accumulator |

Oneliner IDs 880000-880099 are used. Vanilla damage text on the locked target (HUD option `EnemyHitEffects`) is left untouched.

## Build and install

1. Open the REDkit project, put the two scripts in `workspace/scripts/local/`, and publish.
2. Copy the generated mod folder into `The Witcher 3\Mods\`.

This repository holds sources only; REDkit build output is ignored.

## Status and open items

- Confirmed in-game: damage detection and classification, colours, size and position of the numbers.
- **Open: NPCChatter.** The numbers use the vanilla NPC oneliner HUD module. If the HUD option `OnelinersModule` ("NPCChatter") is off they may not be shown. Not tested yet; test with the option on and off.
- Not yet confirmed in-game: DoT per-second totals, behaviour of the 12-number cap in heavy combat.
- Unverified: whether `@wrapMethod` on the `OnTick` event stays stable across all situations (it compiles).
- Distribution (Workshop) not done yet; see `docs/workshop-description.md` for the draft description.
