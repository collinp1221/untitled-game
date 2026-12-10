# Swinging Sandbags (Footwork)

**Status:** Concept chosen (D-042). Details proposed, not agreed.
**Trains:** Footwork (+SPD, dodge chance)
**Code:** none yet
**Tests:** none yet

Shared rules (endless, lives, ramp, multiplier, score → XP) are in
[../systems/training-minigames.md](../systems/training-minigames.md). This doc covers only what's specific.

## Concept

The training yard has a row of sandbags hanging from a beam. The coach sets them
swinging toward you. Each bag swings out of its lane, through the spot where you
stand, and back. You step left and right between lanes to stay clear. It's about
**reading the arcs**: each bag has its own rhythm (rope length), so the safe lane
keeps changing. Evading, not hitting, which fits Footwork.

## Proposed design

### Layout and input (keyboard)
- A row of **lanes** (3 at first, up to 5). The hero stands in one lane.
- **Left / Right** (A / D or arrows) step one lane. A step is nearly instant (~0.08 s).
- Side view of the yard from behind the hero: bags swing toward the camera, so a bag
  grows and drops lower as its pass approaches. A **shadow** on the floor of its lane
  grows too, the main timing cue.

### Swings
- Each lane has a bag with its own **swing period** (rope length). It **passes** the
  hero's row once per period. If you're in that lane at the moment of the pass, you're hit.
- Periods differ between bags, so passes drift in and out of sync and the pattern
  keeps changing (the "yard fills up" feel).
- **Always solvable:** the coach holds a bag back (delays its release) if it would
  leave no reachable safe lane. Tests check this over long simulated runs.

### Scoring: you have to dodge, not hide
- A **dodge** = a bag passes through a lane you stood in within the last 1.0 s. Standing
  in a quiet lane earns nothing, so camping doesn't pay.
- **Perfect dodge** = you left that lane within the last 0.3 s before the pass (a close call).
  It's worth more and builds the streak faster.
- Points use the shared multiplier (streak of dodges, a hit drops it).
- **Hit** = lose a life (3 lives, shared rules). Brief invulnerability after a hit.

### Difficulty tiers (placeholder numbers, TODO(tuning))
| Tier | Lanes | Bags | Swing period | New element |
|---|---|---|---|---|
| 1 | 3 | 3 | 3.0–3.6 s | none, slow and readable |
| 2 | 3 | 3 | 2.4–3.0 s | faster |
| 3 | 4 | 4 | 2.4–3.0 s | a fourth lane |
| 4 | 4 | 4 | 2.0–2.6 s | faster |
| 5 | 5 | 5 | 2.0–2.6 s | a fifth lane |
| 6 | 5 | 5 | 1.8–2.4 s | **side-swingers**: some bags swing sideways across 2 lanes |
| 7+ | 5 | 5 | −5% per tier | more side-swingers |

Tier-ups come after a per-tier number of dodges, like Strike Calls (shared `hits_per_tier`).

### In the world
A second **trainer** in the starting town: `trainer swinging_sandbags`.

### Build plan (rough, breadth first)
1. Logic: `SwingingSandbagsGame` with explicit time (`update(now)`, `step(dir, now)`),
   using the shared `MinigameRun`. Tuning as data (`data/minigames/swinging_sandbags.tres`).
2. Tests: dodge and perfect-dodge rules, hits, tier-ups, and a long simulated run
   proving a safe lane is always reachable.
3. Scene: placeholder drawing (beam, ropes, bags, shadows, hero), plus `--autoplay`.
4. Town trainer, XP into Footwork.

## Open questions

- Should Footwork's level make the minigame easier (e.g. faster steps)?
- A dash (two lanes at once) as a later element, or a different minigame's thing?
