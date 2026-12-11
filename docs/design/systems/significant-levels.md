# Significant skill levels

**Status:** Idea (proposal for review, 2026-12-10). Nothing here is agreed yet.
**Code:** none yet (would touch `game/systems/skills/`, `xp_gain.gd`, `scenes/common/xp_gain_view.gd`, the status screen)
**Tests:** none yet

## Purpose

M2's second system (D-055 Q6). Getting stronger must feel great (D-048), but with big
numbers (D-047) one level is tiny: +0.1 ATK. Significant levels give the climb **landmarks**:
certain levels are worth stopping for, get their own spectacle, and give something you can
feel. They also make "train a bit more" concrete: you aren't just 12 levels short, you're
12 levels from *Adept*.

## Today

- Skills unlock things at set levels: Cleave (Swordplay 200), Riposte (Parry 200),
  Composure +1 Starting Focus at 50 and +1 Max Focus at 100/300, Perception's ranges at 15/40/60.
- The result screen shows a gold line and a fanfare only for **ability and trait unlocks**.
  One-off stat milestones (Composure's Focus, Perception's ranges) pass silently. That's a gap
  this proposal fixes either way.
- The levels are unrelated per skill, so there's no shared sense of "a big level".

## Proposal

### 1. One shared ladder of ranks
Every skill uses the same **rungs**, and each rung is a named **rank** the skill reaches:

| Level | Rank (placeholder names) | Region 1 reach |
|---|---|---|
| 10 | Novice | Every trained skill, minutes in |
| 25 | Apprentice | Early |
| 50 | Journeyman | Mid region |
| 100 | Adept | Main skills, mid region |
| 200 | Expert | Swordplay before the guardian |
| 300 | Veteran | Needs a multiplier or two (region 2) |
| 500 | Master | Region 2–3 |
| 1,000 | Grandmaster | Far later |
| 2,000, 5,000, 10,000, … | Legend, Mythic, Transcendent, … | The Disgaea-style tail: ever sillier titles |

Why a shared ladder: the player learns it once, it reads the same across all skills and the
status screen, and it fits the XP curve (5 × 1.01^L). Up to 300, each rung costs about
2–4× the total XP of the one before. Past that the gaps grow fast: 500 costs about 8× as
much as 300, and 1,000 about 150× as much as 500. That's where guardian and shrine
multipliers come in, pushing new rungs into reach.

**Region 1 estimate:** by the guardian, Swordplay reaches Expert (200) and Footwork/Parry
reach Adept (100). That's about 4–5 rank-ups for each main skill over ~100 minutes, roughly
one every 15–20 minutes of play per skill.

### 2. Every rank gives something
- **A rank bonus (all skills):** each rank adds **+10% to the skill's per-level effects**
  (compounding: Adept ×1.46, Expert ×1.61, Grandmaster ×2.14). Swordplay 200 at Expert gives
  20 × 1.61 = 32 ATK instead of 20. This goes through the stat pipeline as a `skill_power:<id>`
  stat that scales that skill's `StatGrant`s, so items or buffs could raise it later too.
  It is a big stacking multiplier, which is the game's pillar. It would need a balance pass
  (lower per-level values, or the boss numbers retuned).
- **Authored unlocks sit on rungs.** Existing unlocks move to the nearest rung, and new ones
  fill the gaps. Proposed:

| Skill | 25 | 50 | 100 | 200 | 300 |
|---|---|---|---|---|---|
| Swordplay | | | *new:* +1% crit chance | Cleave (stays) | *new idea:* a double-strike chance |
| Footwork | | | *new idea:* a free first move (acts first on turn 1) | | *new idea:* a counter after a dodge |
| Parry | | | | Riposte (stays) | |
| Composure | | +1 Starting Focus (stays) | +1 Max Focus (stays) | | +1 Max Focus (stays) |
| Perception | notice +1 (was 15) | sight +1 (was 60) | notice +1 (was 40) | | |
| Endurance | | | *new idea:* Second Wind (once per fight, heal at low HP) | | |

  Perception's milestones change from D-077 (15/40/60) to sit on rungs. A thorough player
  still reaches the first one in region 1.

### 3. Spectacle
On the result screen (training, combat), and in the exploration log for Perception:
- **Normal levels** stay as they are (flash, sparks, rising note).
- **A rank-up** stops the bar for a beat:
  - a full-width banner ("SWORDPLAY — ADEPT!") with a bigger fanfare and a screen flash;
  - the bar takes the rank's color from then on;
  - one gold line lists what the rank gives: the rank bonus, plus the authored unlock if any.
- **Every milestone is shown,** stat ones included, closing today's gap.
- The **status screen** shows each skill's rank next to its level, plus "Next: Expert at 200".
- In the overworld, a Perception rank-up gets a gold log line, not a banner.

## Data

- `data/skills/ranks.tres` (new `SkillRanks` resource): the rungs, names, colors and
  rank bonus. It's shared by all skills, with no per-skill ladders.
- `SkillDef` effects keep `min_level`. A data test checks that every authored unlock sits on a rung.
- `skill_power:<id>` stats are created per skill (base 1.0) and fed by the rank bonus.

## Interactions

- **Skills / Stats:** the rank bonus is a modifier (source `rank:<skill>`). `StatGrant`
  values scale with `skill_power:<id>`.
- **XP gain screen:** rank-up banners, and milestone lines for every effect.
- **Status screen:** ranks and the next rung.
- **Balance:** the rank bonus raises power at every stage. The balance script reruns, and
  the boss numbers (D-067) may need retuning.
- **Stat ceilings (D-047):** rank bonuses reach the 60% dodge/parry ceiling sooner. This
  doesn't answer "levels past a ceiling", but rank unlocks are a natural home for idea (b)
  there (new behaviors at high ranks).

## Open questions (for the user)

- **SL1.** Should all skills share one ladder (proposed), or should each skill have its own
  significant levels?
- **SL2.** Are the rungs right (10, 25, 50, 100, 200, 300, 500, 1,000, then 2,000, 5,000, …)?
- **SL3.** Should ranks give a universal bonus? If so, +10% per rank compounding (proposed),
  something smaller, or nothing, with only authored unlocks?
- **SL4.** Rank names: placeholder "Novice … Grandmaster, Legend, Mythic …", or do you have
  a style in mind (plain, funny, per-skill flavor like "Blade Adept")?
- **SL5.** Which new authored unlocks do you want in M2? Proposed: Swordplay 100 crit +1%,
  Footwork 100 first move, Endurance 100 Second Wind. The double strike and dodge counter
  would come later.
- **SL6.** Should Perception's milestones move onto rungs (25 / 50 / 100), changing D-077's
  15 / 40 / 60?
