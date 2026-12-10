# Core loop

**Status:** Mostly agreed. Items under *Proposed* still wait on the user.

## Direction (agreed)

Three pillars: **Training, Exploration, Combat** (D-008). One **solo hero** (D-013).

- **Training is the "real" game** and should be the most fun part. Its main form
  is minigames: you play one, and your score becomes skill XP.
  Inspirations: *Swords & Souls* and *Cauldron*.
- **Combat is the reason to train.** Turn-based auto-battle with some player input (see below).
- **Exploration** happens on a larger world map with subareas (towns, dungeons, …).
  The world should feel mysterious and *full*, with valuable rewards hidden everywhere.

### The loop (D-009)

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

Each pillar must produce something the other two need:

| From ↓ / To → | Training | Combat | Exploration |
|---|---|---|---|
| **Training** | — | Stats, abilities | Field skills that open some hidden or blocked places |
| **Combat** | Progress that raises skill caps. Gold/materials | — | Bosses and guardians unlock new regions |
| **Exploration** | Progress that raises skill caps. New minigames, trainers, gear | Equipment, consumables, optional tough fights | — |

### Skills are the unit of training (D-010)
Minigames train **Skills** (levelled, with XP). There are combat skills
(e.g. Swordplay, Parry, Magic) and field skills (e.g. Climbing, Perception, Lockpicking).
Skills are diverse (D-015): besides stat bonuses they can grant behaviors such
as chances to parry, dodge or counter, and abilities. See `systems/skills.md`.

### Training pacing: skill caps raised by progress (D-011)
Training is never rationed (no energy or timers), but each skill has a **cap**.
Caps go up through combat and exploration progress (beating bosses, reaching
regions, finding things). Training stays unlimited, while its ceiling comes from
the other two pillars.

### Field skills as world keys, used sparingly (D-012)
Some places and secrets need a trained skill level (Climbing 10 for a cliff,
Perception 25 to spot a hidden cave). This is a **spice, not the main gating
structure**: use it for optional secrets and shortcuts more than for critical-path progress.

### Combat interaction (D-014, roughly agreed)
Turns resolve automatically. The player shapes the fight through:
- **Before the fight:** tactics, i.e. priority rules for what to use when.
- **During the fight:** a limited resource (e.g. "Focus") to manually trigger
  an ability or a short action input at key moments.
- **Full auto** toggle for grinding.

Details will be refined when combat is designed.

## Proposed (not agreed)

- **P3: Exploration unlocks training.** Most new minigames, trainers, higher-tier
  minigame variants and training gear are found in the world. This is the main reward of exploring.
- **P4: Combat rewards.** Gold and materials buy training upgrades. Abilities come from combat.
- **P6: Escalation layers (later).** Disgaea/Cauldron-style rebirth/prestige,
  item worlds, etc. Noted so early systems don't rule them out.

## Open questions

- How are caps raised exactly? Per-skill, global "rank", or per region?
- Do abilities come from skill levels, combat, or both?
- Is the world map tile-based (FF-style), free-roam, or node-based?
