# Strike Calls (Swordplay)

**Status:** Rough prototype, playable (D-020, D-021). Fine details revisited after playtesting.
**Trains:** Swordplay
**Code:** `game/systems/minigames/strike_calls/` (logic), `game/scenes/minigames/strike_calls/` (scene)
**Data:** `game/data/minigames/strike_calls.tres`
**Tests:** `game/tests/systems/test_strike_calls_game.gd`

**Built so far:** tiers 1-4 (every-other-beat → every beat → centre zone → feints),
endless after that with +8 BPM per tier. Placeholder shapes and generated sounds.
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
3 lives. The run ends when they're gone. Proposed: regain 1 life (up to 3) on each
new difficulty tier, so a strong player can recover from early slips.

### Score & multiplier (two incentives)
```
points per hit = base(judgment) × tier_value × multiplier
base:          Perfect 10, Good 5                       # TODO(tuning)
tier_value:    1 + 0.5 × (tier - 1)                     # endurance: later = worth more
multiplier:    x1 → x2 at streak 10 → x3 at 25 → x4 at 50 → x5 at 100 ...   # skill
```
- A Miss **drops the multiplier one step** instead of resetting it, which hurts
  without wiping out a long run.
- `tier_value` rewards surviving longer even if you miss sometimes.
- Final score → Swordplay XP: `xp = score × 0.1` (placeholder).

### Difficulty tiers
The tier rises every 16 hits (≈ 4 bars). Each tier is a small "level up" within the run:

| Tier | Tempo | New element |
|---|---|---|
| 1 | 60 BPM | Calls on every other beat, 4 zones |
| 2 | 70 | Calls on every beat |
| 3 | 80 | **Centre** zone added |
| 4 | 90 | **Feints:** red calls you must *not* strike |
| 5 | 100 | **Doubles:** two zones at once (press both) |
| 6 | 110 | **Holds:** strike and hold until the ring finishes |
| 7 | 120 | **Combos:** the coach calls 3–4 strikes in advance, then you play them without markers |
| 8+ | +8 BPM per tier | Everything mixed, denser. No cap |

Calls are generated procedurally from a seed, with rules per tier (no hand-made charts).

## Build plan
1. Shared minigame core (lives, score, multiplier, tiers, `ended(score)` → XP). Pure logic + tests.
2. Strike Calls logic: beat clock, call generation, judgment. Pure logic, tested with simulated input.
3. Playable placeholder scene: simple shapes, a generated drum sound, keyboard input.
4. Hook the result into the hero's Swordplay XP.

Tiers 1–4 are enough for the first playable version. Doubles, holds and combos come after.

## Open questions (revisit after playtesting, D-020)
- Is the keyboard layout right? Should mouse be an option from the start?
- Is "a miss drops the multiplier one step" the right amount of punishment?
- Regain a life per tier?
- Does Swordplay level affect the minigame (e.g. a slightly wider Good window)?
