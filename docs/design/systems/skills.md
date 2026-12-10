# Skills

**Status:** Prototype
**Code:** `game/systems/skills/` (`skill_def.gd`, `skill.gd`, `skill_effect.gd`,
`stat_grant.gd`, `trait_unlock.gd`, `ability_unlock.gd`); `game/systems/hero/`
(`hero.gd`, `granted_set.gd`)
**Tests:** `game/tests/systems/test_skill.gd`, `test_skill_effects.gd`, `test_hero.gd`, `test_granted_set.gd`

## Purpose

Skills are the unit of training (D-010). Minigames give skill XP. Caps on skill
levels are the training pacing mechanism (D-011): combat and exploration progress raises them.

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
- `StatGrant(parry_chance, +0.005 per level)`
- `TraitUnlock(parry, min_level 1)`
- `TraitUnlock(riposte, min_level 25)`: counterattack after a successful parry.

## Rules

- A skill starts at **level 0** with a cap of `starting_cap`. Nothing is active at level 0.
- XP to go from level L to L+1:
  ```
  xp_to_next(L) = xp_base × (L + 1) ^ xp_growth      # placeholder: 100 × (L+1)^1.5
  ```
- XP carries over between levels, and one big XP gain can give several levels.
- At the cap, leveling stops and **extra XP is discarded** (placeholder rule, see open questions).
- `raise_cap(n)` only ever raises the cap.
- Everything a skill grants is tagged with source `skill:<id>`. On level-up the Hero
  clears that source (stat modifiers, traits, abilities) and re-applies every
  active effect, so grants are replaced, never stacked.

The **Hero** (solo, D-013) owns a `StatBlock`, its skills, and two `GrantedSet`s
(`traits`, `abilities`). An id in a `GrantedSet` stays present while *any* source
grants it, so a trait from both a skill and an item survives losing one of them.

## Data

`SkillDef` resources (id, name, effects, starting cap, XP curve) in
`game/data/skills/*.tres`. Combat-only skills (D-030, D-031) set `source = COMBAT`,
`starts_hidden`, a `discovery_text`, and `xp_triggers` (see `combat.md`). Training
skills have no triggers. The data test enforces this. `HeroDef` (base stats + starting skills) in `game/data/hero/`.
`game/tests/data/test_game_data.gd` validates all of it.

### Starter set (agreed, D-017)

Stats: **HP, ATK, DEF, SPD**, plus trait stats **parry_chance, dodge_chance**.
Base values are in `game/data/hero/starting_hero.tres` (HeroDef).

| Skill | File | Effects (placeholder numbers) | Training minigame idea |
|---|---|---|---|
| Swordplay | `data/skills/swordplay.tres` | +2 ATK/level. Cleave ability at 10 | Slash targets as they appear |
| Parry | `data/skills/parry.tres` | +0.5% parry_chance/level. Parry trait at 1, Riposte at 10 | Deflect incoming strikes with good timing |
| Footwork | `data/skills/footwork.tres` | +1 SPD and +0.4% dodge_chance/level. Dodge trait at 1 | Dodge / rhythm |

All start with cap 10 and the default XP curve. M1 needs only **one** minigame
working end to end (proposed: Swordplay).

## Interactions

- **Stats:** stat grants and trait chances both go through `StatModifier`s.
- **Combat:** reads `hero.traits`, `hero.abilities` and trait stats (not built).
- **Exploration:** reads skill levels for field checks (not built).
- **Training minigames:** a score becomes XP for one or more skills (not built).
- **Combat / exploration progress** raises caps (not built). How exactly is an open question.

## Open questions

- XP earned while at the cap: discard it, bank it for later, or convert it to something else?
- Are caps raised per skill, through a global rank, or per region?
- Does a skill's XP curve differ per skill, or is there one shared curve?
