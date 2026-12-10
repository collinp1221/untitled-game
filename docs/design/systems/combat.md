# Combat

**Status:** Designed (structure agreed). Details proposed.
**Code:** none yet (fights are stubbed as instant wins in exploration)
**Tests:** none yet

## Purpose

The reason to train (D-008). Fights test the hero's build, and they pay out
gold, loot, hero levels, cap progress, and XP for combat-only skills.

## Agreed

- **Turn-based, auto-resolving.** The player shapes fights through pre-fight
  **tactics**, a limited **Focus** resource, and a **full-auto** toggle (D-014).
- **Solo hero** (D-013) **vs groups** of 1–3 enemies, larger later (D-028).
- **Speed timeline turn order (D-027):** a visible queue of upcoming turns. Higher
  SPD means more frequent turns (like FF10's CTB).
- **Focus = trigger abilities manually (D-029):** spend Focus to make the hero use
  a chosen ability right away, overriding tactics.
- **Rewards (D-030):** gold and loot, **hero level** (the grinding path), and **cap
  progress** from bosses and guardians.
- **Combat-only skills (D-030):** some skills gain XP *only* from combat and
  can't be trained with minigames. Training skills get **no** XP from combat.

## Proposed details (not agreed)

### Turn timeline
Each unit has a countdown `delay`. The unit with the lowest delay acts, then:
```
delay += action_cost / SPD        # Attack costs 100. Heavy abilities cost more
```
The next ~8 turns are previewed, so a speed difference is visible at a glance.
Ties go to the hero.

### Actions
- **Attack:** single target, power 1.0.
- **Abilities** from `hero.abilities` (D-016). Example: **Cleave** hits every enemy at power 0.7, cost 130.
- Enemies have their own attacks, each tagged with a **type**: `weapon`, `natural`
  (claws, bites) or `magic`. Traits care about this.

### Damage (scales to huge numbers)
```
damage = ATK × power × ATK / (ATK + DEF) × random(0.9, 1.1)
```
Ratio-based, so it behaves the same at 10 ATK and at 10 million ATK. Disgaea-style
escalation doesn't break the maths. Placeholder.

### Traits (from skills, D-016)
- **Dodge** (`dodge_chance`): avoid any non-magic attack completely.
- **Parry** (`parry_chance`): deflect **weapon** attacks (not bites or magic), taking no damage.
- **Riposte:** after a successful parry, an instant free counterattack.

The order is dodge → parry → hit.

### Tactics
An ordered list of rules: the first one whose condition holds is used.
```
1. If 2+ enemies         → Cleave
2. If an enemy < 30% HP  → Attack (that enemy)
3. Always                → Attack (lowest HP)
```
Conditions: enemy count, own HP %, target HP %. Targets: lowest HP, highest ATK,
first. **Rough version:** a fixed default set. The tactics editor comes later.

### Focus
Gain 1 Focus each hero turn and 1 each time the hero takes a hit (max 3).
Spending 1 to 3 Focus triggers a chosen ability immediately, as an extra action
outside the timeline. Rough version: a number key per ability.

### Hero level (grinding)
Enemies give combat XP. Hero level grants stat modifiers (source `level`, e.g.
+HP/+ATK/+DEF per level). There is **no level cap**: this is the open-ended grinding
path, separate from capped skills.

### Combat-only skills
Same skill system (levels, caps, effects), but XP comes from things that happen in fights. Examples:
- **Endurance:** XP from taking hits. Grants HP and later damage reduction.
- **Battle Sense:** XP from fights won. Grants Focus gain and later starting Focus.

A `source` field on `SkillDef` (training / combat) keeps the two kinds apart.

### HP and defeat
- **HP carries over between fights.** Inns restore it, which gives towns and inns a purpose.
- **Defeat:** you wake at the last inn you visited with full HP and lose 10% of your
  carried gold. Nothing else is lost.

### Enemies as data
`EnemyDef` resources: name, stats, attacks (with types), rewards (XP, gold range,
drops). Encounter entries can say "bat ×1–3".

### Presentation (rough)
Side view: hero on the left, enemies on the right, HP bars, the turn timeline
across the top, and a combat log. Speed control x1 / x2 / x4. Full auto resolves instantly.

### Rough M1 slice (breadth first, D-021)
1. Timeline, Attack and Cleave, and the Dodge / Parry / Riposte traits.
2. Enemies: slime, bat, wolf (weapon-less), and the stone warden guardian. Groups of 1–3.
3. Fixed default tactics, plus Focus via number keys.
4. Gold and hero XP/levels as rewards. Guardians keep raising caps.
5. HP persists, inns heal, defeat sends you to the inn.
6. One combat-only skill (Endurance) to prove the idea.

## Open questions

- Items and equipment in combat (potions, weapons that change attack type)? Probably a later milestone.
- Is fleeing allowed?
- Do visible overworld enemies respawn?
