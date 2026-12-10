# Balance reference

Measured pacing of the current systems, to design areas and enemies against. Numbers
change whenever tuning does: re-run the balance script and update this page.
The sample overworld, town and cave are placeholders that will be replaced (user,
2026-12-10), so their enemies are not tuned: what matters here is the system pacing.

**Tool:** `game/tools/balance_sim.gd`, a headless report (command in `CLAUDE.md`). It prints XP
per training run, skill levels per XP, and fight win rates for hero builds against
enemy groups (`--builds=`, `--groups=`, `--seeds=`).

## Measured 2026-12-10 (after D-047)

### Training XP per run
A perfect bot; a run ended when it reaches tier T. Real players score less.

| Run ends at | Time | XP (Strike Calls / Swinging Sandbags) |
|---|---|---|
| Tier 3 | ~15 s | 17 / 17 |
| Tier 5 | ~25 s | 84 / 90 |
| Tier 7 | ~35–40 s | 239 / 274 |
| Tier 9 | ~50 s | 511 / 555 |

### Skill levels from XP (5 × 1.01^L per level, no multipliers)

| From | +100 XP | +300 XP | +1000 XP |
|---|---|---|---|
| Lv 0 | 18 | 47 | 110 |
| Lv 100 | 107 | 120 | 155 |
| Lv 200 | 202 | 207 | 224 |
| Lv 300 | 301 | 303 | 309 |
| Lv 400 | 400 | 401 | 403 |

So a few good runs reach Lv 100–150, and the soft cap bites around **Lv 300–400**
(Swordplay +30–40 ATK) until XP multipliers arrive. Each ×2 multiplier moves that
point up ~70 levels.

### Combat-only skills
About 20 fights against single wolves: Endurance ~Lv 40 (+10 HP). 20 fights against
ember bats: Fire Resistance ~Lv 22 (+2.2%).

### Fights
- Starting hero (Lv 1, ATK 12, DEF 7, HP 100): beats single sample enemies, loses to
  two wolves and the Stone Warden.
- After ~1–2 training runs (Swordplay 60, Footwork 40, hero Lv 2, ATK 20): beats the Warden
  every time, with about a third of HP left. Before D-047 the same took roughly 4–10 runs.
- **Fights are cliffs:** win rate goes from 0% to 100% over a small change in build
  (e.g. a 300-HP Warden: 0% at Swordplay 60, 85% at 90, 100% at 120). Damage varies
  only ±10% and early dodge/parry chances are tiny, so an auto battle is close to a
  pure stat check. Focus actions (not simulated) widen the window a little.

## Design notes for new areas
- Set a gate by picking the build a player should have (from the training tables
  above) and checking the area's fights with the script.
- Because fights are cliffs, a gate is sharp: a step of ~30 Swordplay levels can turn
  a wall into an easy win. Whether fights should have more variance is an open question.
