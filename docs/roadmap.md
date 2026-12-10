# Roadmap

## Current focus

**Breadth first (D-021):** get a rough version of every pillar into the game before
polishing any. Training (Strike Calls) and exploration (overworld, town, cave) now
exist in rough form. Fights are stubbed as instant wins. Combat structure is agreed (D-027 to D-030).
Next step: the user approves the combat details, then we build the rough slice.

## Milestones

### M0: Foundation ✅
- [x] Pick engine (Godot 4, GDScript, 2D): 2026-12-09
- [x] Docs + CLAUDE.md structure: 2026-12-09
- [x] Headless test runner: 2026-12-09
- [x] Stat + modifier core (prototype): 2026-12-09

### M1: Rough slice of all three pillars (rescoped 2026-12-09, D-021)
Everything rough and placeholder. Goal: the whole Train → Fight → Explore loop exists.
- [x] Core loop, skill effect model, starter stats/skills: 2026-12-09
- [x] Skill system + hero (stats, skills, traits, abilities): 2026-12-09
- [x] **Training:** shared minigame core + Strike Calls rough pass: 2026-12-09
- [x] **Exploration:** overworld + town + cave, fog, hidden shrine, guardian (fights stubbed): 2026-12-09
- [ ] **Combat:** design, then a rough auto-battle against one enemy type
- [ ] **Loop hookups:** combat/exploration progress raises skill caps (shrines and guardians done; real combat pending)
- [ ] Save / load of progression
- [ ] Hub / stat screen showing where numbers come from (a rough placeholder hub exists)

### Later (unordered)
- Strike Calls: playtest pass (see "Revisit after playtesting"), then doubles, holds, combos, real art/audio.
- Swinging Sandbags minigame (likely Parry or Footwork).
- Items, more minigames, more progression layers.

## Done log

- 2026-12-09: Project set up (M0).
- 2026-12-09: Core loop and pillars agreed (D-008 to D-014).
- 2026-12-09: Strike Calls rough prototype playable. Breadth-first plan adopted (D-021).
- 2026-12-09: Rough exploration slice playable (D-026).
