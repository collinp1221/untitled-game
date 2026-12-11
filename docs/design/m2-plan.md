# M2 plan: the real opening

**Status:** Agreed (2026-12-10, D-055). The questions from the proposal are answered.
Sub-designs (region 1, the Parry minigame, significant levels, Perception) are reviewed
one at a time before they're built.

## Goal

M2 builds the **real first region of the game**, designed rather than sampled and tuned
with the balance script. It is a complete stretch of play of roughly 45–90 minutes, from a
fresh hero waking in town to beating the region's guardian. The sample maps are removed
once it replaces them.

Not in M2: real art and audio (placeholders stay), the intro sequence and story beyond
flavor text, crit-damage skills, tactics, levels past the 60% ceiling, escalation layers (P6).

## Answers (D-055)

| # | Question | Answer |
|---|---|---|
| Q1 | One map per region, or continuous? | **One continuous overworld**, tentatively. Revisit when region 2 is built |
| Q2 | How many regions to plan? | **Sketch three, build only region 1** |
| Q3 | Theme of region 1 | **Classic RPG starter area.** A small starter town with people to talk to, plains, woods, some caves. The hero wakes in the town with no memories (D-056); the intro sequence comes in a later wave |
| Q4 | Crit skills | **Crit chance from a precision minigame** (a later wave). Crit damage is undecided; it's the next wave's topic |
| Q5 | New minigame in M2 | **Parry**, later **moved out of M2** (D-076): region 1 keeps its two minigames |
| Q6 | Systems in M2 | **Significant skill levels and one field skill.** Tactics and the 60% ceiling come later |
| Q7 | Sample maps | **Removed** when region 1 replaces them |
| Q8 | Art | **Placeholders** for now |

## Regions (sketch)

1. **Region 1: the starter valley.** Built in M2. Draft: [regions/region-1.md](regions/region-1.md).
2. **Region 2: where magic begins (D-053).** Past region 1's guardian. Brings MATK/MDEF,
   magic training and the first magic-using enemies. Theme to be decided.
3. **Region 3: placeholder.** Likely where crits and luck come into their own (the
   precision minigame, a luck skill). Theme to be decided.

On one continuous overworld, region 2 and 3 are later parts of the same map: region 1
ends at the guardian's pass, and the land beyond stays sealed until region 2 is built.

## Order of work

1. ~~Answer Q1–Q8~~ (done 2026-12-10).
2. **Region 1 on paper:** map sketch, zones and encounter tables, enemies and their
   gimmicks, gates and pacing targets. Reviewed by the user before any building.
3. New enemies (data), then the maps (overworld part, town, caves), then balance-script passes.
4. ~~**Parry minigame**~~: moved to a later wave (D-076). Parry trains by fighting and its shrine.
5. **Significant skill levels:** built (D-078, D-079): [systems/significant-levels.md](systems/significant-levels.md).
6. **Perception (field skill):** built (D-077), noticing replaces searching: [systems/perception.md](systems/perception.md).
6b. **Added 2026-12-10 (user):** a second look at combat (it isn't engaging enough yet), and
    more skills gained through combat or exploration. Discussion first.
7. A playtest by the user, tuning, then the sample maps are removed.
