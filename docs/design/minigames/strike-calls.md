# Strike Calls (Swordplay)

**Status:** Rough prototype, playable (D-020, D-021). Fine details revisited after playtesting.
**Trains:** Swordplay
**Code:** `game/systems/minigames/strike_calls/` (logic), `game/scenes/minigames/strike_calls/` (scene)
**Data:** `game/data/minigames/strike_calls.tres`
**Tests:** `game/tests/systems/test_strike_calls_game.gd`

**Built so far:** a smooth density ramp, then centre zone and feints, endless
after that with +6 BPM per tier (see the tier table). Placeholder shapes and generated sounds.
Not built: doubles, holds, combos, mouse input, audio latency calibration.

Follows the shared minigame rules (D-018): endless, ramps up, lasting longer pays more, score → XP.

## Concept

A training yard with a wooden dummy. The coach beats a drum. Spots on the dummy
are *called* (lit up, coach barks "High!") and you strike them **on the beat**.
It starts as a slow, calm drill and ends as a frantic, pounding one.

## Proposed design

### Targets & input (keyboard first)
Five zones on the dummy:

| Zone | Keys |
|---|---|
| High (head) | W / ↑ |
| Left | A / ← |
| Right | D / → |
| Low (legs) | S / ↓ |
| Centre (body) | Space (introduced in a later tier) |

Keyboard gives the tightest rhythm timing. Clicking zones with the mouse could be
an alternative scheme later.

### Reading the beat
- A call appears **one beat early**: the zone lights up and a ring closes in on
  it, landing exactly on the beat (approach-circle style). You can always see when to strike.
- The drum plays every beat, whether or not a call lands on it. The tempo is the
  heartbeat of the minigame, so audio matters a lot.

### Judgment
| Result | Window (placeholder) | Effect |
|---|---|---|
| Perfect | ±50 ms | Full points, streak +1 |
| Good | ±120 ms | Reduced points, streak +1 |
| Miss | outside window / wrong zone / no strike | Lose a life, multiplier drops |

Striking when nothing is called, or striking a feint, also counts as a Miss.

### Lives
3 lives. The run ends when they're gone. You regain 1 life (up to 3) on every 3rd
tier reached (tiers 4, 7, 10, ...): shared rule, D-044. Every tier was too generous.

### Score & multiplier (two incentives)
```
points per hit = base(judgment) × tier_value × multiplier
base:          Perfect 10, Good 5                       # TODO(tuning)
tier_value:    1 + 0.5 × (tier - 1)                     # endurance: later = worth more
multiplier:    x1 → x2 at streak 10 → x3 at 25 → x4 at 50 → x5 at 100 ...   # skill
```
- A Miss **drops the multiplier one step** instead of resetting it, which hurts
  without wiping out a long run.
- A Perfect counts **double** toward the streak and the next tier (shared rule, D-046).
- `tier_value` rewards surviving longer even if you miss sometimes.
- Final score → Swordplay XP: `xp = score × 0.1` (placeholder).

### Difficulty tiers (current tuning, after playtest 1)
Each tier needs a set number of hits (`hits_per_tier`, where the last value repeats).
Early tiers raise call **density** in small steps at a steady tempo, using 8-beat
call patterns (`x` = call, `.` = rest). Then tempo and new elements take over.
A test keeps each step at ≤ ~25% more calls per second than the one before.

| Tier | Hits | Tempo | Pattern | Calls/s | New element |
|---|---|---|---|---|---|
| 1 | 8 | 75 | `x.x.x.x.` | 0.63 | Every other beat, 4 zones |
| 2 | 10 | 75 | `x.x.x.xx` | 0.78 | |
| 3 | 10 | 75 | `x.xxx.xx` | 0.94 | |
| 4 | 12 | 75 | `x.xxxxxx` | 1.09 | |
| 5 | 12 | 75 | every beat | 1.25 | |
| 6 | 14 | 80 | every beat | 1.33 | **Centre** zone |
| 7 | 16 | 85 | every beat | 1.42 | **Feints** |
| 8+ | 16 | +6 per tier | every beat | rising | No cap |

Planned later: **doubles** (two zones at once), **holds**, **combos** (called in advance, played without markers).

## Playtest log

- **2026-12-09, playtest 1:** "Pretty fun" and it "does feel like training".
  Tier 1 took too long, and the jump from tier 1 to 2 was too abrupt. → Tier 1
  shortened (8 hits instead of 16 at 75 BPM, ~13 s instead of ~32 s), and density
  now ramps in five small steps instead of doubling.

## Build plan
1. Shared minigame core (lives, score, multiplier, tiers, `ended(score)` → XP). Pure logic + tests.
2. Strike Calls logic: beat clock, call generation, judgment. Pure logic, tested with simulated input.
3. Playable placeholder scene: simple shapes, a generated drum sound, keyboard input.
4. Hook the result into the hero's Swordplay XP.

Tiers 1–4 are enough for the first playable version. Doubles, holds and combos come after.

- **2026-12-10:** a life back every **5th** tier (tiers 6, 11, 16…), like Swinging Sandbags (D-069).

## Open questions (revisit after playtesting, D-020)
- Is the keyboard layout right? Should mouse be an option from the start?
- Is "a miss drops the multiplier one step" the right amount of punishment?
- Does Swordplay level affect the minigame (e.g. a slightly wider Good window)?
