# Swinging Sandbags (Footwork)

**Status:** Rough prototype, playable (D-042, approved 2026-12-09). Numbers are placeholders.
**Trains:** Footwork (+SPD, dodge chance)
**Code:** `game/systems/minigames/swinging_sandbags/` (logic), `game/scenes/minigames/swinging_sandbags/` (scene)
**Data:** `game/data/minigames/swinging_sandbags.tres`
**Tests:** `game/tests/systems/test_sandbags_game.gd`
**Play:** the `F` trainer in the starting town, or run the scene directly (`--autostart`, `--autoplay`).

Shared rules (endless, lives, ramp, multiplier, score → XP) are in
[../systems/training-minigames.md](../systems/training-minigames.md). This doc covers only what's specific.

## Concept

The training yard has a row of sandbags hanging from a beam. The coach sets them
swinging toward you. Each bag swings out of its lane, through the spot where you
stand, and back. You step left and right between lanes to stay clear. It's about
**reading the arcs**: each bag has its own rhythm (rope length), so the safe lane
keeps changing. Evading, not hitting, which fits Footwork.

## Design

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
| 7+ | 5 | 5 | −5% per tier, floor 1.2 s | side-swingers as tier 6 |

Tier-ups come after a per-tier number of dodges, like Strike Calls (shared `hits_per_tier`).

### In the world
A second **trainer** in the starting town: `trainer swinging_sandbags`.

### Built so far
All of the above except: "more side-swingers" past tier 6 (the chance stays at 25%).
Bags swing in for half a period and back for half a period, fastest at the pass so the
moment of impact is sharp. They wait at the back while the coach holds them. 0.6 s before
a pass the shadow turns red and a yellow ring closes on it, landing exactly at the pass
(the Strike Calls cue).
Implementation notes:
- A step first resolves every pass due by its timestamp, so a late frame can't
  turn a finished pass into a hit.
- **Fairness (playtest 1 fix):** within any 0.8 s window (`fair_window`, TODO(tuning)),
  passes never cover every lane, so there's always a lane to stand in long enough to react.
  The coach holds bags back to keep this true. The first version only checked passes within
  0.35 s of each other, which allowed chains a human couldn't dodge. A test checks the rule
  over 4 seeds × 5 minutes, and a bot survives 10 simulated minutes with no hits.
- Endless tiers have a minimum swing period (1.2 s). Without it, periods shrank toward
  zero and the run stalled.

### Original build plan
1. Logic: `SwingingSandbagsGame` with explicit time (`update(now)`, `step(dir, now)`),
   using the shared `MinigameRun`. Tuning as data (`data/minigames/swinging_sandbags.tres`).
2. Tests: dodge and perfect-dodge rules, hits, tier-ups, and a long simulated run
   proving a safe lane is always reachable.
3. Scene: placeholder drawing (beam, ropes, bags, shadows, hero), plus `--autoplay`.
4. Town trainer, XP into Footwork.

## Playtest log

- **Playtest 1 (2026-12-10):** not as tight as Strike Calls. (1) Some patterns felt
  undodgeable: fixed with the fair-window rule and a sharper timing cue (above).
  (2) More lanes made it *easier*, not harder: each bag keeps its own pace, so a new lane
  is just more room. Open, see below.

## Open questions

- **Difficulty structure (playtest 1):** how should the ramp work so it gets harder?
  Options proposed to the user.

- Pacing: the bot clears tiers fast late on (tier ~20 at 4 minutes). Probably fine for
  humans, but check in the playtest whether tiers should need more dodges.

- Should Footwork's level make the minigame easier (e.g. faster steps)?
- A dash (two lanes at once) as a later element, or a different minigame's thing?
