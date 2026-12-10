# Exploration

**Status:** Prototype. Rough M1 slice built (D-021, D-026).
**Code:** `game/systems/exploration/` (`explorer.gd`, `map_data.gd`, `map_marker.gd`, `terrain.gd`, `world_state.gd`); scene `game/scenes/exploration/`
**Data:** `game/data/maps/*.map` (overworld, start_town, cave)
**Tests:** `game/tests/systems/test_explorer.gd`, map checks in `game/tests/data/test_game_data.gd`

## Purpose

The third pillar. A mysterious, *full* world with valuable rewards hidden everywhere.
Exploring feeds training (new minigames, XP shrines, gear) and leads to
fights. See [../core-loop.md](../core-loop.md).

## Agreed (2026-12-09)

- **Overworld + subareas (D-022).** A large overworld map you walk across. Towns,
  dungeons, caves and so on are entered as their own smaller maps. Secrets can hide at both scales.
- **Tile-by-tile movement (D-023)** on a grid, like early Final Fantasy.
- **Encounters: both kinds (D-024).** Visible enemies in some places, random encounters in others.
- **Exploration rewards that feed training (D-025):**
  - **New minigames / trainers:** trainers, training equipment, harder minigame variants.
  - **XP shrines:** hidden shrines or relics that multiply one skill's XP for good (D-047).
  - **Gear and items:** chests and secret spots.
- Field skills gate some spots, sparingly (D-012).
- Region-wide discovery records ("12/15 secrets found") are **not** wanted for now.

## Details (approved, D-026)

### Where each encounter type is used
- **Overworld:** visible enemies. You can see danger and choose to fight it. Strong
  ones guard treasure and paths.
- **Dungeons and wild zones** (deep forest, caves): random encounters, which
  bring the classic "push deeper" tension. Each area has a danger level that sets enemy strength.
- **Bosses and guardians:** always visible, fixed fights. Beating them opens paths
  and gives a training XP multiplier (guardians, D-047).

### Making the world feel mysterious and full
- **Fog of war:** unexplored map is dark and reveals as you walk, so there's always
  an edge to push.
- **Something every few screens.** A rough density target: one notable thing
  (chest, secret, shrine, trainer, landmark, guardian) per ~10×10 tiles of overworld.
- **Hidden tiles:** some secrets are invisible until searched or noticed. A
  Perception-type field skill could reveal them automatically.
- **Landmarks** visible from a distance (a tower, a glowing tree) that pull you toward them.
- **Rumors** from townsfolk hint at secrets ("they say the old well isn't dry").

### Towns
A town is a small map with: **trainers** (minigames), a **shop**, an **inn**
(rest, and maybe save), and **townsfolk** (rumors). Later: town-specific trainers
found only there.

### Dungeons
Denser and more dangerous. They have random encounters, chests, maybe a shrine,
and a boss at the end. Later: generated dungeons for endless post-game depth
(Disgaea item-world spirit, P6).

### How maps are made (D-026)
Maps are written as **ASCII text files** with a legend (`.` grass, `^` mountain,
`~` water, `T` town, `D` dungeon, `$` chest, …). The game turns them into tiles.
This makes maps easy to author and edit as text, by the user or by Claude, and
easy to review in diffs. A visual editor can come later if needed. Map logic
(grid, movement, triggers, fog) is pure logic with tests. Scenes only draw it.

### Rough M1 slice (breadth first, D-021)
Placeholder coloured tiles throughout:
1. Overworld, about 40×30 tiles, with fog of war.
2. A starting town: a trainer (opens Strike Calls), an inn, one rumor NPC.
3. One cave dungeon: random encounters, a chest, a hidden shrine that multiplies Swordplay XP.
4. A few visible enemies and one guardian on the overworld.
5. Fights are **stubbed** (instant placeholder result) until combat exists, which is designed next.

## Map file format

Maps are `game/data/maps/<id>.map`. The overworld is `overworld`, and the hero starts at its `@`.

```
[map]
name = Greyfang Cave
ground = :              ; terrain under marker tiles
fog = true              ; unexplored tiles stay dark
encounter_rate = 0.08   ; random-encounter chance per step
encounters = bat, slime

[markers]
@ = spawn
E = door overworld C    ; door <map> [<arrival symbol>, default @]
S = shrine swordplay 5 hidden

[grid]
#######
#@:::S#
###E###
```

- **Terrain:** `.` grass, `"` forest, `=` road (walkable). `^` mountain, `~` water,
  `#` wall (blocked). `_` floor and `:` cave floor are walkable. Defined in `terrain.gd`.
- **Marker kinds:**

| Kind | Args | Behavior |
|---|---|---|
| `spawn` | none | Arrival point (`@` by convention) |
| `door` | `<map> [<symbol>]` | Step on it to go to that map, arriving on `<symbol>` |
| `enemy` | `<enemy id> [<enemy id>...]` | Visible. Bump to fight that group. Gone once beaten, back when you next enter the map (D-040) |
| `elite` | `<enemy id> [<enemy id>...]` | Like enemy, but never respawns. Guards treasure and paths |
| `guardian` | `<id> <xp factor>` | Like enemy. Beating it multiplies all training XP by the factor, once (D-047) |
| `chest` | `gold <n>` or `item <item id> [<count>]` | Bump to open once |
| `shrine` | `<skill> <xp factor>` | Bump once to multiply that skill's XP by the factor (default 2) |
| `trainer` | `<minigame id>` | Bump to open the minigame |
| `shop` | `<shop id>` | Bump to open that shop (`data/shops/`) |
| `smith` | none | Bump to craft and upgrade |
| `inn` | none | Rest: full HP, and the hero wakes here after a defeat |
| `npc` / `sign` | free text | Bump to read |

- Add `hidden` at the end of any marker to make it invisible until the hero searches (F) next to it.
- Comments outside `[grid]` start with `;`. `tests/data/test_game_data.gd` checks
  that every map parses, every door target exists, and every shrine or trainer
  references something real.

## Open questions

- Does the overworld have its own random encounters at all, or none?
- What happens on defeat (back to the last inn, lose something)?
- Day/night, weather, or other world state? (Probably later.)
