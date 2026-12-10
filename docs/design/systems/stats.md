# Stats & modifiers

**Status:** Prototype
**Code:** `game/systems/stats/` (`stat.gd`, `stat_modifier.gd`, `stat_block.gd`)
**Tests:** `game/tests/systems/test_stat.gd`, `test_stat_block.gd`

## Purpose

The single pipeline through which a character gets stronger. Every progression
system (levels, items, training, buffs, …) contributes `StatModifier`s rather
than writing to stats directly. That keeps stacking rules in one place, makes
"where did this number come from?" answerable, and lets a source's effects be
removed cleanly.

## Rules

A `Stat` has a `base` value and a list of modifiers. Each modifier has a `type`,
a `value` and a `source` (a StringName such as `&"item:iron_sword"`).

```
final = (base + Σ FLAT) × (1 + Σ PERCENT_ADD) × Π (1 + PERCENT_MULT)
```

- `FLAT`: added to base. `value = 10` → +10.
- `PERCENT_ADD`: summed together, then applied once. `value = 0.5` → +50%.
  Two +50% give +100%, not +125%.
- `PERCENT_MULT`: each one multiplies separately (compounds). `value = 0.5` → ×1.5.
  This is the "over the top" lever. Use it deliberately.

`remove_modifiers_from(source)` strips everything one source applied.

**Ceilings (D-047):** a stat can have a hard `ceiling`: the final value is clamped to it.
`dodge_chance` and `parry_chance` stop at 60% (placeholder, `HeroDef.stat_ceilings`).
`get_uncapped_value()` gives the value before the ceiling, so the UI can show "(max)".

A `StatBlock` is a named set of stats (e.g. the hero's), keyed by StringName id.
It can strip a source's modifiers across all of its stats at once.

Values are `float` (64-bit), which covers magnitudes up to ~1e308. Integers are
exact only up to ~9e15. See decision D-006.

## Data

Starter stats (D-017): HP, ATK, DEF, SPD, plus trait stats parry_chance and
dodge_chance. Trait chances and strengths are stats (D-016). Base values are in
`game/data/hero/starting_hero.tres`. Every stat a skill references must exist there (enforced by a test).

## Interactions

Every progression system will feed this one. Skills already do (source `skill:<id>`).

## Open questions

- Primary vs derived stats (e.g. ATK derived from STR)? The starter set has no derived stats.
- How big should numbers get? (affects D-006) Hard ceilings exist for chance stats (D-047).
- What should levels past a stat's ceiling do? See open-questions.md.
- Do we need more modifier types (e.g. overrides, caps, "per level" scaling)?
- Should the formula order be data-configurable per stat?
