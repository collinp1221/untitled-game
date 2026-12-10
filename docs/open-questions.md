# Open questions

Remove an entry when it's settled, and log the answer in `decisions.md`.

## Design

- **Core loop leftovers:** P6 (escalation layers) in `design/core-loop.md`, for later.
- **Rare skills that grow fast (idea from the user, for later):** some skills are rare to
  unlock (tiny trigger chance, unusual conditions), but once discovered they level faster
  than their unlock rate suggests. Needs: a per-skill XP-gain multiplier or a split
  between "discovery chance" and "XP chance after discovery". See `systems/combat.md`.
- **Item details:** effect model reuse, upgrade costs, shops/smith, potions as Focus actions, M1 slice. See `design/systems/items.md`.
- **Combat tuning:** every number in `data/enemies/`, the damage formula, Focus gain and learning chances are placeholders. Revisit after playtesting.
- **Skill caps:** raised per skill, by a global rank, or per region? What raises them exactly?
- **XP at cap:** discard it (current placeholder), bank it, or convert it to something else?
- **Abilities:** do they come from skill levels, combat, or both?
- **Perspective:** top-down is implied by the tile world map (D-022, D-023). Confirm, including for towns and dungeons?
- **Stats:** primary vs derived stats? (starter set agreed in D-017)
- **Number ceiling:** how big should numbers get? (affects D-006)
- **Setting / story / tone:** anything decided?
- **Art style:** pixel art, hand-drawn, other? Who makes the art?

## Revisit after playtesting

The user wants to play first, then decide these (D-020):

- **Strike Calls:** keyboard layout, and whether mouse is an option.
- **Strike Calls:** a miss drops the multiplier one step. Is that the right punishment?
- **Strike Calls:** regain a life on each new tier?
- **Strike Calls:** should Swordplay level make the minigame easier (e.g. a wider Good window)?
- **Strike Calls:** all numbers (timing windows, BPM curve, points, hits per tier, XP rate).

## Technical

- **Exporting builds:** `.map` files aren't Godot resources, so an export preset must include `*.map` (non-resource files filter). Handle this when the first build is made.
