# Skills

**Status:** Prototype
**Code:** `game/systems/skills/` (`skill_def.gd`, `skill.gd`, `skill_effect.gd`,
`stat_grant.gd`, `trait_unlock.gd`, `ability_unlock.gd`); `game/systems/hero/`
(`hero.gd`, `granted_set.gd`)
**Tests:** `game/tests/systems/test_skill.gd`, `test_skill_effects.gd`, `test_hero.gd`, `test_granted_set.gd`

## Purpose

Skills are the unit of training (D-010). Minigames give skill XP. Skills have **big
numbers** (D-047): hundreds or thousands of levels, each worth a little. There is **no
cap**: rising XP costs make a soft cap, and progress gives XP multipliers that lift it.

**Skills are diverse (D-015).** A skill isn't just a stat booster. Some skills
give stat bonuses, while others give behaviors: a Parry skill that can deflect
certain weapon attacks, or chances to dodge, block or counterattack. Each skill
should feel distinct.

## Effect model (agreed, D-016)

A skill has a list of **effects** (`SkillEffect` resources). Each effect becomes
active at `min_level` (default 1), and it can scale with level from there. Kinds:

| Kind | Class | What it does | Example |
|---|---|---|---|
| **Stat bonus** | `StatGrant` | Adds a `StatModifier`: `flat + per_level × level` | Swordplay: +2 ATK per level |
| **Trait** (passive) | `TraitUnlock` | Adds a trait id to `hero.traits`. Its chance or strength is a stat | Parry: may deflect melee weapon attacks, with odds from `parry_chance` |
| **Ability** (active) | `AbilityUnlock` | Adds an ability id to `hero.abilities`, used through tactics or Focus (D-014) | Swordplay 20: "Cleave" |
| **Field use** | (none needed) | Exploration checks read `hero.get_skill_level()` directly (D-012) | Climbing 10 scales a cliff |

- **Trait chances and strengths are stats** (`parry_chance`, `counter_chance`,
  `dodge_chance`, …). Items, buffs and other skills boost them through the same
  modifier pipeline, so Disgaea-style stacking works for behaviors too.
- **Combat owns trait and ability rules.** Skills only unlock them and feed their numbers.
- **Milestones:** a `StatGrant` with `per_level = 0`, `flat = X` and `min_level = N`
  is a one-off bonus at level N.

Example, a **Parry** skill (placeholder numbers):
- `StatGrant(parry_chance, +0.00025 per level)` (0.025%, D-047)
- `TraitUnlock(parry, min_level 1)`
- `TraitUnlock(riposte, min_level 200)`: counterattack after a successful parry.

## Rules

- A skill starts at **level 0**. Nothing is active at level 0. **No cap** (D-047).
- XP to go from level L to L+1 grows ~1% per level:
  ```
  xp_to_next(L) = xp_base × xp_growth ^ L        # placeholder: 5 × 1.01^L
  ```
  Level 100 costs ~14 XP, level 500 ~720, level 1000 ~105,000. That steepness is the
  **soft cap**: doubling your XP buys roughly 70 more levels, not double the levels.
- XP carries over between levels, and one big XP gain can give many levels.
- **XP multipliers (D-047).** `Hero.train()` multiplies XP by `Hero.xp_multiplier(skill)`:
  ```
  multiplier = def.xp_multiplier × stat(training_xp:<skill>) × stat(training_xp)   # last one: training skills only
  ```
  - `training_xp`: guardians multiply it (x2 each, placeholder). Going back to old skills
    after a guardian is fast again.
  - `training_xp:<skill>`: that skill's shrines multiply it (x2, placeholder).
  - `def.xp_multiplier`: per-skill data, for rare skills that grow fast.
  Bonuses are `PERCENT_MULT` modifiers tagged with their source (`guardian:<key>`,
  `shrine:<key>`), granted once per source, saved with the hero (`xp_bonuses`).
- **Chance stats have hard ceilings** (`dodge_chance`, `parry_chance`: 60%, placeholder,
  see `stats.md`). Levels past it add nothing to that stat (open question).
- Everything a skill grants is tagged with source `skill:<id>`. On level-up the Hero
  clears that source (stat modifiers, traits, abilities) and re-applies every
  active effect, so grants are replaced, never stacked.

The **Hero** (solo, D-013) owns a `StatBlock`, its skills, and two `GrantedSet`s
(`traits`, `abilities`). An id in a `GrantedSet` stays present while *any* source
grants it, so a trait from both a skill and an item survives losing one of them.

## Data

`SkillDef` resources (id, name, effects, XP curve, `xp_multiplier`) in
`game/data/skills/*.tres`. Combat-only skills (D-030, D-031) set `source = COMBAT`,
`starts_hidden`, a `discovery_text`, and `xp_triggers` (see `combat.md`). Exploration
skills (D-077) set `source = EXPLORATION` and use triggers for exploration events
(`revealed_tile`, `noticed`, `sensed`). Training skills have no triggers, and only they get
the guardians' training XP multiplier. The data test enforces this. `HeroDef` (base stats + starting skills) in `game/data/hero/`.
`game/tests/data/test_game_data.gd` validates all of it.

### Starter set (agreed, D-017)

Stats: **HP, ATK, DEF, SPD**, plus trait stats **parry_chance, dodge_chance**.
Base values are in `game/data/hero/starting_hero.tres` (HeroDef).

| Skill | File | Effects (placeholder numbers) | Training minigame idea |
|---|---|---|---|
| Swordplay | `data/skills/swordplay.tres` | +0.075 ATK/level. Cleave ability at 250 | Strike Calls |
| Parry | `data/skills/parry.tres` | +0.022% parry_chance/level (max 60%). Parry trait at 1, Steady Guard at 50, Riposte at 250 | not built (D-076) |
| Footwork | `data/skills/footwork.tres` | +0.045 SPD and +0.018% dodge_chance/level (max 60%). Dodge trait at 1, Light Step at 50 | Swinging Sandbags |

**Ranks (D-078, D-079):** every skill climbs one shared ladder of named ranks (50, 100,
250, 500, 1,000, …, D-080), and each rank multiplies its per-level effects by 1.1, compounding. See
`significant-levels.md`. The per-level numbers here are before that bonus.

Combat-only: Endurance +0.24 HP/level and Recovery at 50, Fire Resistance +0.0621% fire_resist/level (100% at
level 1000 with its ranks; past that it absorbs, D-038). **Composure (D-060):** learned by spending Focus
(6 XP per point); +0.00087 Focus per turn/level, +1 Starting Focus at 50, +1 Max Focus at 100
and 250. **Perception (D-077, field skill):** learned by exploring; notice range +1 at 50 and 250, sight +1 at 100 (D-080, see `perception.md`). All numbers are placeholders (D-047: ~20x the
levels of the first version, each worth 1/20).

## Interactions

- **Stats:** stat grants and trait chances both go through `StatModifier`s.
- **Combat:** reads `hero.traits`, `hero.abilities` and trait stats (not built).
- **Exploration:** reads skill levels for field checks (not built).
- **Training minigames:** a score becomes XP for one or more skills (not built).
- **Combat / exploration progress** gives XP multipliers: guardians (all training XP), shrines (one skill).

## Open questions

- What do levels past a stat ceiling do? (open-questions.md)
- Tuning: curve, per-level effects, multiplier sizes.
- Does a skill's XP curve differ per skill, or is there one shared curve?
