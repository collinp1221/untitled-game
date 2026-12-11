# Swinging Sandbags (Footwork)

**Status:** Rough prototype, playable (D-042; waves since D-043). Numbers are placeholders.
**Trains:** Footwork (+SPD, dodge chance)
**Code:** `game/systems/minigames/swinging_sandbags/` (logic), `game/scenes/minigames/swinging_sandbags/` (scene)
**Data:** `game/data/minigames/swinging_sandbags.tres`
**Tests:** `game/tests/systems/test_sandbags_game.gd`
**Play:** the `F` trainer in the starting town, or run the scene directly (`--autostart`, `--autoplay`).

Shared rules (endless, lives, ramp, multiplier, score → XP) are in
[../systems/training-minigames.md](../systems/training-minigames.md). This doc covers only what's specific.

## Concept

The training yard has a row of sandbags hanging from a beam, one over each lane. The
coach swings them at you **on a beat**, in waves. You step left and right to stay clear.
Later waves swing several bags at once, and you have to find the gap. Evading, not
hitting, which fits Footwork.

## Design (D-043)

### Layout and input (keyboard)
- A row of **lanes** (3 at first, up to 5), one bag hanging over each. The hero stands in one lane.
- **Left / Right** (A / D or arrows) step one lane. Steps are instant.
- Side view of the yard from behind the hero: bags swing toward the camera, growing and
  dropping lower as they come. A **shadow** in the lane grows too.
- **Timing cue:** 0.6 s before a hit, the shadow turns red and a yellow ring closes on
  it, landing exactly at the hit (the Strike Calls cue). Bags swing fastest at the hit,
  so the moment of impact is sharp.

### Waves
- The coach releases **waves** on a steady tempo (`wave_interval`). Every bag in a wave
  hits at the same moment.
- Each wave **aims at the hero's lane** (where you stand when it's called, one interval
  before the hit), so every wave makes you move.
- Each wave **always leaves at least one lane open**, at most `max_gap_distance` lanes from
  the hero (per tier: 2 until tier 6, then 4). A gap more than 2 lanes away gets **extra time**:
  the wave comes 0.25 s later per extra lane and its bags start swinging that much earlier
  (`extra_time_per_far_lane`, TODO(tuning), D-045). The red shadow and ring appear that much
  earlier too, so the extra warning is visible.
- The tempo never drops below `min_interval` (0.7 s), so there's always time to read the
  next wave and move.

### Scoring: you have to dodge, not hide
- A **dodge** = a bag passes through a lane you stood in within the last 1.0 s.
  Passing through a lane counts: sweeping across three lanes just before a three-bag
  wave scores three dodges. Kept on purpose (D-044): it feels good.
- **Close call** (perfect) = you left that lane within the last 0.3 s. Worth double points,
  and counts double toward the streak and the next tier (shared rule, D-046).
- Points use the shared multiplier (streak of dodges, a hit drops it).
- **Hit** = the run ends and training starts over at tier 1 (one life, D-073).

### Difficulty: speed first, then patterns (placeholder numbers, TODO(tuning))
| Tier | Lanes | Bags per wave | Wave interval | New element |
|---|---|---|---|---|
| 1 | 3 | 1 | 1.6 s | none, slow and readable |
| 2 | 3 | 1 | 1.3 s | faster |
| 3 | 3 | 1–2 | 1.3 s | **pairs**: find the gap |
| 4 | 3 | 1–2 | 1.1 s | faster |
| 5 | 4 | 2–3 | 1.1 s | a fourth lane, wider waves |
| 6 | 5 | 2–4 | 1.1 s | a fifth lane: one gap among five |
| 7 | 5 | 2–4 | 1.05 s | **long dashes**: the gap can be up to 4 lanes away (with extra time) |
| 8+ | 5 | 2–4 | −5% per tier, floor 0.7 s | faster |

With waves, more lanes make it **harder**: the gap gets smaller relative to the yard
and can be further away. Tier-ups come after a per-tier number of dodges (shared `hits_per_tier`).

### In the world
A second **trainer** in the starting town: `trainer swinging_sandbags`.

### Implementation notes
- A step first resolves every wave due by its timestamp, so a late frame can't turn a
  finished pass into a hit.
- Tests check over 3 seeds × 5 minutes that every wave aims at the hero, leaves a gap
  within reach, and respects the tempo floor. A bot survives 400 simulated seconds to tier 7+ with no hits.

## Playtest log

- **Playtest 1 (2026-12-10):** not as tight as Strike Calls.
  - Some patterns felt undodgeable.
  - More lanes made it *easier*: each bag swung at its own pace, so a new lane was just more room.
  - First fixes: a fairness window and a sharper timing cue (the ring). Then the user
    chose "fixed lanes, more bags", tried it, and found more bags felt weird.
  - Settled on **waves** (D-043): speed-only ramp, then harder patterns (several bags at
    once), then more lanes, which now make it harder.
- **Playtest 2 (2026-12-10):** sweep scoring feels good, keep it. Lives came back too fast
  (both minigames): now every 3rd tier. A wave left its only gap 4 lanes away, too far to
  reach in time: the gap is now always within 2 lanes (D-044).
- **Playtest 3 (2026-12-10):** better. Far gaps could work as a harder pattern if the
  player gets more time for the distance: tier 7 "long dashes" (D-045), to try.
- **Playtest 4 (2026-12-10):** the extra time for far gaps was invisible, because the ring
  appeared with the same 0.6 s notice. It now appears earlier by the extra time. Close calls
  (and Strike Calls Perfects) now count double for streak and tier (D-046).

- **Playtest 5 (2026-12-10):** lives still came back too often (close calls count double
  toward tiers since D-046, so tiers come fast). Swinging Sandbags now gives a life back
  every **5th** tier (tiers 6, 11, 16…); Strike Calls followed (D-069).
- **2026-12-10:** lives dropped entirely: one hit and you're back to tier 1 (D-073).

## Open questions

- Pacing: the bot clears tiers fast late on. Check in the playtest whether tiers should need more dodges.
- Should Footwork's level make the minigame easier (e.g. a slightly longer warning)?
- A dash (two lanes at once) as a later element, or a different minigame's thing?
