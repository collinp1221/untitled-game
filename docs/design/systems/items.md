# Items & equipment

**Status:** Designed (structure agreed). Details proposed.
**Code:** none yet
**Tests:** none yet

## Purpose

The third kind of exploration reward (D-025), and a power layer of its own. Gear makes
the hero stronger through the same pipeline as everything else: stat modifiers plus
granted behaviors (D-015). Upgrading keeps favorite gear relevant forever (Disgaea spirit).

## Agreed (2026-12-09)

- **Slots (D-034):** weapon, armor, and 2 accessories.
- **What gear does (D-034):** stats, plus **traits and abilities** (same effect model as
  skills), plus the **weapon sets the attack's type and element** (e.g. a fire sword).
- **Sources (D-035):** chests and secrets, shops, enemy drops, crafting from materials.
- **Escalation (D-036):** gear is **upgradable** with no level cap. Favorite pieces stay
  relevant instead of being replaced.

## Proposed details (not agreed)

### Item kinds
| Kind | Stacks | Examples |
|---|---|---|
| Weapon | no | Wooden Sword, Iron Sword, Ember Blade |
| Armor | no | Padded Vest, Leather Armor |
| Accessory | no | Duelist's Ring (Riposte), Ember Charm (+fire_resist) |
| Consumable | yes | Potion (heal 50 HP) |
| Material | yes | Slime Gel, Bat Wing, Wolf Pelt, Ember Scale |

### Gear reuses the skill effect model
An `ItemDef` holds the same `SkillEffect` list as a skill (StatGrant, TraitUnlock,
AbilityUnlock). The effect's "level" is the item's **upgrade level** (+0, +1, ...),
so a StatGrant with `flat = 5, per_level = 2` gives ATK 5 at +0 and 25 at +10.
Effects are tagged with source `equip:<slot>`, so unequipping removes them cleanly.
One mechanism serves both skills and gear, with no new stat maths (architecture rule 2).

### Weapons and attacks
A weapon has `attack_type` (weapon / magic) and `element` (none, fire, ...). The hero's
Attack and abilities use them. A fire sword teaches the *enemy* nothing, but fire-weak
enemies take more damage (resist below 0 = weakness, same formula).
No weapon = unarmed: natural type, low power.

### Upgrading (D-036)
At a **smith**: +1 upgrade level costs gold and materials, both growing with the level.
```
gold cost  = base_value × 1.5 ^ upgrade_level      # TODO(tuning)
materials  = the item's upgrade material × (1 + upgrade_level / 3)
```
Later: an item-world-style dungeon *inside* an item as the deep upgrade path (P6).

### Shops, drops, crafting
- **Shop** marker in towns: `shop <shop id>`. A `ShopDef` lists items and prices. Selling pays 50%.
- **Drops:** `EnemyDef.drops = [{item, chance}]`. Materials are common, gear is rare.
- **Crafting** at the smith: `RecipeDef` = materials + gold → item. The smith also upgrades.
- **Chests:** `chest item <item id>` (the current placeholder becomes real).

### Consumables in combat
Potions can be used from the status screen, or in battle **as a Focus action**
(1 Focus: drink now, outside the timeline). This ties items to the Focus mechanic.

### Inventory
No weight or size limit for now. Gear pieces are individual (each has its own upgrade
level). Consumables and materials stack.

### Save format
Inventory and equipment are added to saves, as save **version 2** (the first real use of
the migration hook: version 1 saves load with an empty inventory and starter gear).

### Rough M1 slice (breadth first, D-021)
1. Item data, inventory, 4 equipment slots, effects applied through the stat pipeline.
2. Weapon attack type and element in combat. Potions as a Focus action.
3. About 12 items (list above). The hero starts with a Wooden Sword and a Padded Vest.
4. Town: a shop and a smith (craft and upgrade). Drops on every enemy. Items in chests.
5. A rough inventory/equipment screen (from the status screen).
6. Save version 2.

## Open questions

- Random affixes/rarity tiers (Diablo-style), or only hand-made items?
- Should training minigames have gear of their own (training weights, etc.)? Not chosen for now.
- Do accessories ever stack the same trait for a stronger effect?
