# Perception (field skill) and hidden things

**Status:** Idea (proposal for review, 2026-12-10). Nothing here is agreed yet.
**Code:** none yet (would touch `game/systems/exploration/` and `data/skills/`)
**Tests:** none yet

## Purpose

M2's one field skill (D-055 Q6). It does two jobs:

1. **Replaces searching.** The user didn't like pressing F next to every suspicious tile.
   Hidden things are now *noticed* by walking near them, with no key to press.
2. **Makes exploring a way to get stronger.** Perception trains by exploring and widens what
   the hero notices, so the world shows more as it grows. Field skills gate optional
   secrets only, sparingly (D-012).

## What's wrong with searching today

- There's no signal: the player either presses F everywhere (busywork) or misses things.
- A search that finds nothing teaches nothing. A secret you aren't ready for looks the same
  as empty ground.
- There's no way to get better at it, so it doesn't fit the game's "everything grows" pillar.

## Proposed rules

### Noticing replaces the search key
- The F key and `Explorer.search()` go. (The autowalk debug flag loses its `F` letter.)
- Every hidden marker has a **level**: `hidden` is level 0, `hidden 20` is level 20.
- After every step, every unfound hidden marker within the hero's **notice radius**
  (Chebyshev distance, so diagonals count) is checked:
  - **Perception ≥ level:** found right away. A message names the clue ("You notice a
    loose stone in the wall…") and the marker appears.
  - **Perception < level:** the first time only, "Something's here, but you can't make it
    out." The tile gets a faint **?** that stays on the map and in the save, so the player
    knows where to come back to.
- **Deterministic, no rolls.** With a random chance, walking past and finding nothing
  wouldn't tell the player whether a secret is there. Without one, "I walked past and saw
  nothing" means nothing is there that they can see yet.

### What Perception gives
Each effect is a stat on the hero (StatModifier pipeline, sourced "Perception skill"):

| Perception | Effect | Stat |
|---|---|---|
| 0 | Notice radius 1 (adjacent tiles), level-0 secrets only | `notice_radius` 1 |
| every point | Can notice secrets up to its level | (the skill level itself) |
| 15 | Notice radius 2 | `notice_radius` +1 |
| 40 | Notice radius 3 | `notice_radius` +1 |
| 60 | Fog reveal radius +1 (see farther as you walk) | `sight_radius` +1 |

These milestones are a natural first user of **significant skill levels** (the next M2
proposal), which will decide how they are announced.

### How it trains (learning by doing, no minigame: D-076)
| Action | XP |
|---|---|
| Each fog tile revealed for the first time | 0.02 |
| Noticing a secret | 10 + its level |
| Sensing a secret you can't make out yet (the first time) | 2 |

All values are TODO(tuning). Perception uses the shared skill curve (5 × 1.01^L per level).
XP is applied right away (it isn't combat, so the victory-only rule of D-065 doesn't apply).

**Estimate for region 1:** about 4,000 overworld tiles get revealed on a thorough pass
(80 XP), plus the caves (about 15), plus 7 or 8 secrets (about 90). That's about 185 XP, or
**Perception about 30**. A player who sticks to the roads ends nearer 12–15.

## Region 1 content

| Secret | Where | Level | Notes |
|---|---|---|---|
| Hidden chests (60, 50, 100 gold) | Hills edge, south meadows | 0 | Today's `hidden` chests, now noticed by walking by |
| Duelist's ring chest | Meadows corner | 0 | Same |
| Swordplay ×2 shrine | Overworld | 0 | Same |
| Footwork ×2 shrine | Dripstone Hollow | 5 | Early taste of "come back later" |
| Parry ×2 shrine | Greyfang Caverns | 10 | |
| **The Perception spot** | Off-path in the hills | **20** | Proposed: a **Composure ×2** shrine (Composure has none yet) |

Rumors and signs stay the hint layer ("they say the old well isn't dry").

## Data

- Map files: `hidden` takes an optional level, `hidden <N>` (default 0). No other format change.
- `data/skills/perception.tres`: the skill, its milestones and its stat effects.
- Save: found markers are already saved. "Sensed" markers (the **?** marks) are new, so the
  save version goes to 5, with a migration that adds Perception 0 to an existing hero.

## Interactions

- **Exploration:** `Explorer` checks for noticing after each step, replacing `search()`.
  The scene draws the **?** marks.
- **Skills / Stats:** a new skill plus `notice_radius` and `sight_radius` stats.
- **Significant skill levels:** Perception 15/40/60 are milestones to show off.
- **Status screen:** Perception appears with the other skills.

## Open questions (for the user)

- **PC1.** Should noticing replace the search key entirely (proposed), or should the key
  stay as an option?
- **PC2.** Deterministic noticing (proposed), or a chance per step that grows with Perception?
- **PC3.** Is the **?** mark for "you can't make it out yet" too much of a hint, or just right?
- **PC4.** Should the hills spot at Perception 20 be a Composure ×2 shrine, or something else
  (gear, gold, a shortcut)?
- **PC5.** Are the training sources right? Revealing fog rewards walking everywhere, and
  some games also give XP for reading signs or talking to people.
- **PC6.** Should Perception do anything in combat? Proposed: no, it stays a field skill
  (crits come from the precision minigame later, D-055 Q4).
