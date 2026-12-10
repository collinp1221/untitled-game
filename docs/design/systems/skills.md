# Skills

**Status:** Prototype
**Code:** `game/systems/skills/` (`skill_def.gd`, `skill.gd`, `stat_grant.gd`), `game/systems/hero/hero.gd`
**Tests:** `game/tests/systems/test_skill.gd`, `test_hero.gd`

## Purpose

Skills are the unit of training (D-010). Minigames give skill XP. Skill levels
make the hero stronger by granting stat modifiers. Caps on skill levels are the
training pacing mechanism (D-011): combat and exploration progress raises them.

## Rules

- A skill starts at **level 0** with a cap of `starting_cap`.
- XP to go from level L to L+1:
  ```
  xp_to_next(L) = xp_base × (L + 1) ^ xp_growth      # placeholder: 100 × (L+1)^1.5
  ```
- XP carries over between levels, and one big XP gain can give several levels.
- At the cap, leveling stops and **extra XP is discarded** (placeholder rule, see open questions).
- `raise_cap(n)` only ever raises the cap.
- **Stat grants:** each `StatGrant` (stat, modifier type, per_level) applies one
  modifier with value `per_level × level` and source `skill:<id>`. When a skill
  levels up, its modifiers are replaced, never stacked.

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
- Do skill levels also unlock abilities?
- Does a skill's XP curve differ per skill, or is there one shared curve?
