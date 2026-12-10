# Exploration

**Status:** Designed (structure agreed). Details proposed.
**Code:** none yet
**Tests:** none yet

## Purpose

The third pillar. A mysterious, *full* world with valuable rewards hidden everywhere.
Exploring feeds training (new minigames, cap-raising shrines, gear) and leads to
fights. See [../core-loop.md](../core-loop.md).

## Agreed (2026-12-09)

- **Overworld + subareas (D-022).** A large overworld map you walk across. Towns,
  dungeons, caves and so on are entered as their own smaller maps. Secrets can hide at both scales.
- **Tile-by-tile movement (D-023)** on a grid, like early Final Fantasy.
- **Encounters: both kinds (D-024).** Visible enemies in some places, random encounters in others.
- **Exploration rewards that feed training (D-025):**
  - **New minigames / trainers:** trainers, training equipment, harder minigame variants.
  - **Cap-raising shrines:** hidden shrines or relics that raise skill caps (D-011).
  - **Gear and items:** chests and secret spots.
- Field skills gate some spots, sparingly (D-012).
- Region-wide discovery records ("12/15 secrets found") are **not** wanted for now.

## Proposed details (not agreed)

### Where each encounter type is used
- **Overworld:** visible enemies. You can see danger and choose to fight it. Strong
  ones guard treasure and paths.
- **Dungeons and wild zones** (deep forest, caves): random encounters, which
  bring the classic "push deeper" tension. Each area has a danger level that sets enemy strength.
- **Bosses and guardians:** always visible, fixed fights. Beating them opens paths
  and counts as combat progress for caps.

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

### How maps are made (tech proposal)
Maps are written as **ASCII text files** with a legend (`.` grass, `^` mountain,
`~` water, `T` town, `D` dungeon, `$` chest, …). The game turns them into tiles.
This makes maps easy to author and edit as text, by the user or by Claude, and
easy to review in diffs. A visual editor can come later if needed. Map logic
(grid, movement, triggers, fog) is pure logic with tests. Scenes only draw it.

### Rough M1 slice (breadth first, D-021)
Placeholder coloured tiles throughout:
1. Overworld, about 40×30 tiles, with fog of war.
2. A starting town: a trainer (opens Strike Calls), an inn, one rumor NPC.
3. One cave dungeon: random encounters, a chest, a hidden shrine that raises the Swordplay cap.
4. A few visible enemies and one guardian on the overworld.
5. Fights are **stubbed** (instant placeholder result) until combat exists, which is designed next.

## Open questions

- Save anywhere, or only at inns / save points?
- Does the overworld have its own random encounters at all, or none?
- What happens on defeat (back to the last inn, lose something)?
- Day/night, weather, or other world state? (Probably later.)
