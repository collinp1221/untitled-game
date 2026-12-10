# Roadmap

## Current focus

**Milestone 1: Core loop prototype.** Scope agreed. The skill system and hero are built.
Next step: the user approves the starter stats/skills (proposal in
`design/systems/skills.md`), then we design the first training minigame.

## Milestones

### M0: Foundation ✅
- [x] Pick engine (Godot 4, GDScript, 2D): 2026-12-09
- [x] Docs + CLAUDE.md structure: 2026-12-09
- [x] Headless test runner: 2026-12-09
- [x] Stat + modifier core (prototype): 2026-12-09

### M1: Core loop prototype (scope agreed 2026-12-09)
The smallest playable Train → Fight loop, with placeholder art. (Exploration comes in M2.)
- [x] Decide the core loop: 2026-12-09
- [x] Skill effect model (stat bonuses, traits, abilities): 2026-12-09
- [ ] Decide the first few stats and skills (proposal in skills.md)
- [x] Skill system: XP, levels, cap, grants stat modifiers: 2026-12-09
- [x] Hero entity holding stats and skills: 2026-12-09
- [ ] One training minigame: score → skill XP
- [ ] One auto-battle fight that uses the hero's stats. Winning raises the skill cap
- [ ] Save / load of progression
- [ ] Stat screen showing values and where they come from

### Later (unordered)
Exploration, items, leveling, more minigames, more progression layers.

## Done log

- 2026-12-09: Project set up (M0).
- 2026-12-09: Core loop and pillars agreed (D-008 to D-014).
