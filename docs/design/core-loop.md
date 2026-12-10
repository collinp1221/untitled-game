# Core loop

**Status:** Draft. The *Direction* section is agreed. Everything under *Proposed*
is Claude's suggestion and is waiting on the user.

## Direction (agreed 2026-12-09)

Three pillars: **Training, Exploration, Combat.**

- **Training is the "real" game** and should be the most fun part. Its main form
  is minigames: you play one, and your score becomes skill/stat XP.
  Inspirations: *Swords & Souls* (minigame score → stat XP) and *Cauldron*
  (minigames feeding a central incremental game).
- **Combat is the reason to train.** It's where training pays off, and it
  motivates leveling skills, gaining abilities, and so on. Turn-based, with
  auto-battle at least as an option. The player may get some ways to act during a fight (TBD).
- **Exploration** happens on a larger world map with subareas (towns, dungeons, …).
  The world should feel mysterious and *full*, with valuable rewards hidden everywhere.
  Candidate: an early-Final-Fantasy-style tile world map with towns.

## Proposed (not agreed)

### The loop

```
        ┌──────────── TRAIN ◄────────────┐
        │  minigames → skill XP → stats  │
        ▼                                │
      FIGHT                           EXPLORE
  tests the build,   ───────────►  new regions, secrets,
  earns gold/loot/   opens regions   new minigames/trainers
  abilities, opens                   to bring home
  regions
```

### What each pillar gives the others

The loop holds together only if each pillar produces something the other two need.

| From ↓ / To → | Training | Combat | Exploration |
|---|---|---|---|
| **Training** | — | Stats, abilities | Field skills that open hidden or blocked places (P2) |
| **Combat** | Gold/materials for training upgrades. Progress that raises skill caps (P4) | — | Bosses and guardians unlock new regions |
| **Exploration** | New minigames, trainers, harder minigame tiers, training gear (P3) | Equipment, consumables, optional tough fights | — |

### P1: Skills are the unit of training
Minigames train **Skills** (levelled, with XP). Skill levels grant `StatModifier`s
(source `skill:<id>`), so they feed the existing stats pipeline. Two kinds:
- **Combat skills**, e.g. Swordplay, Archery, Guard, Magic.
- **Field skills**, e.g. Climbing, Swimming, Perception, Lockpicking.

### P2: Field skills gate exploration
A Metroidvania-style world where the "keys" are trained skill levels:
- Climbing 10 scales a cliff.
- Perception 25 reveals a hidden cave.
- Lockpicking opens a vault.

This makes the world feel full (there's always a spot you can't reach *yet*), and
it gives training a second purpose beyond combat.

### P3: Exploration unlocks training
New minigames, trainers, higher-tier variants of minigames you already have, and
training equipment are found or bought out in the world. This is the main reward
of exploring.

### P4: Combat supplies what training can't
Gold and materials buy training upgrades. Combat also earns abilities. Boss
fights act as progression gates: they open new regions and/or raise skill caps.

### P5: Combat interaction model
Turns resolve automatically. The player shapes the fight through:
- **Before the fight:** tactics, i.e. priority rules for what to use when (in the spirit of FF12 "gambits").
- **During the fight:** a limited resource (e.g. "Focus") that lets the player
  manually trigger an ability or a short action-command input at key moments.
- **Full auto** toggle for grinding easy content.

### P6: Escalation layers (later, not for M1)
Disgaea/Cauldron-style meta-progression: rebirth/prestige, item worlds, and so on.
Noted here so early systems don't rule them out.

## Open questions

- **Training pacing:** what stops the player from training forever and skipping
  combat and exploration? Options: energy/stamina, skill caps raised by progress,
  diminishing returns, or no limit.
- Which combat interaction model (P5 or something else)?
- Do field skills gate exploration (P2)?
- Is the world map tile-based (FF-style), free-roam, or node-based?
- Solo protagonist or a party?
