# Skills

**Status:** Prototype
**Code:** `game/systems/skills/` (`skill_def.gd`, `skill.gd`, `stat_grant.gd`), `game/systems/hero/hero.gd`
**Tests:** `game/tests/systems/test_skill.gd`, `test_hero.gd`

## Purpose

Skills are the unit of training (D-010). Minigames give skill XP. Caps on skill
levels are the training pacing mechanism (D-011): combat and exploration progress raises them.

**Skills are diverse (D-015).** A skill isn't just a stat booster. Some skills
give stat bonuses, while others give behaviors: a Parry skill that can deflect
certain weapon attacks, or chances to dodge, block or counterattack. Each skill
should feel distinct.

### Proposed effect model (not agreed)

A skill has a list of **effects**. Each effect either scales with level or
unlocks at a level threshold (a milestone). Kinds of effect:

| Kind | What it does | Example |
|---|---|---|
| **Stat bonus** | Adds a `StatModifier` (built today as `StatGrant`) | Swordplay: +2 ATK per level |
| **Trait** (passive) | Unlocks a conditional combat behavior. Its chance or strength is itself a stat | Parry: may deflect melee weapon attacks, with odds from `parry_chance` |
| **Ability** (active) | Unlocks a combat action, used through tactics or Focus (D-014) | Swordplay 20: "Cleave" |
| **Field use** | Exploration checks read the skill level directly (D-012) | Climbing 10 scales a cliff |

Making trait chances and strengths into **stats** (parry_chance, counter_chance,
dodge_chance, …) means items, buffs and other skills can boost them through the
same modifier pipeline, so Disgaea-style stacking works for behaviors too.
Combat owns the trait *rules*. Skills only unlock them and feed their numbers.

Example, a **Parry** skill:
- Level 1 unlocks the Parry trait.
- Each level adds +0.5% `parry_chance` (placeholder numbers).
- Level 25 unlocks Riposte (counterattack after a successful parry).

## Rules

- A skill starts at **level 0** with a cap of `starting_cap`.
- XP to go from level L to L+1:
  ```
  xp_to_next(L) = xp_base × (L + 1) ^ xp_growth      # placeholder: 100 × (L+1)^1.5
  ```
- XP carries over between levels, and one big XP gain can give several levels.
- At the cap, leveling stops and **extra XP is discarded** (placeholder rule, see open questions).
- `raise_cap(n)` only ever raises the cap.
- **Stat grants** (the only effect kind built so far): each `StatGrant` (stat,
  modifier type, per_level) applies one modifier with value `per_level × level`
  and source `skill:<id>`. When a skill levels up, its modifiers are replaced, never stacked.

The **Hero** (solo, D-013) owns a `StatBlock` plus its skills, and re-applies a
skill's grants automatically when it levels up.

## Data

`SkillDef` resources (id, name, grants, starting cap, XP curve). The skills will
live in `game/data/skills/*.tres` once the starter set is agreed.

### Proposed starter set (not agreed)

Stats: **HP, ATK, DEF, SPD.**

| Skill | Kind | Grants (placeholder) | Training minigame idea |
|---|---|---|---|
| Swordplay | Combat | ATK | Slash targets as they appear |
| Guard | Combat | DEF, HP | Block incoming projectiles |
| Footwork | Combat | SPD | Dodge / rhythm |

M1 needs only **one** of these working end to end (proposed: Swordplay).

## Interactions

- **Stats:** every skill level feeds `StatModifier`s.
- **Training minigames:** a score becomes XP for one or more skills (not built).
- **Combat / exploration:** progress raises caps (not built). How caps get raised is an open question.

## Open questions

- XP earned while at the cap: discard it, bank it for later, or convert it to something else?
- Are caps raised per skill, through a global rank, or per region?
- The effect model above: stat bonuses, traits, abilities, field use.
- Are trait chances stats (proposed), or fixed values per skill level?
- Does a skill's XP curve differ per skill, or is there one shared curve?
