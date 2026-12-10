# M2 proposal: the real opening

**Status:** Proposal (2026-12-10), waiting on the user. Nothing here is agreed until it
moves into `roadmap.md` and `decisions.md`. Questions to decide are marked **Q1–Q8**.

## Goal

M1 proved every pillar works in rough form. The current maps are a sample that will be
replaced (2026-12-10). **M2 builds the real first region of the game**: designed, not
sampled, and tuned with the balance script. It should be a complete stretch of play,
roughly 45–90 minutes, from a fresh hero to beating the region's guardian. That stretch is
where the core promise has to land: you train, you visibly get stronger, the world opens.

Not in M2: real art and audio (placeholder visuals stay), story beyond flavor text,
escalation layers (P6).

## 1. World structure

Proposal: the world is a **chain of regions**. Each region has:
- **Its own overworld map:** zones with their own encounter tables, safe roads,
  landmarks and secrets (about one per 10×10 tiles, D-026).
- **A town:** trainers, a shop, a smith, an inn and rumors. A town may add a trainer
  the earlier towns don't have.
- **One or two dungeons:** denser, more dangerous, with a chest or shrine payoff.
- **Elites:** guarding treasure and shortcuts.
- **A guardian:** blocks the way to the next region. Beating it multiplies training XP
  (D-047), which makes going back to old skills efficient again.
- **New ways to get stronger:** at least one new skill or minigame, and new gear.
- **Optional field-skill secrets:** used as a spice, never on the main path (D-012).

- **Q1. One overworld per region, or one big continuous overworld?** I suggest one per
  region, joined at its edges or a pass. Maps stay small enough to edit as text, and
  each region gets its own look and fog to uncover.
- **Q2. How many regions to plan for now?** I suggest sketching three in one line each
  (region 1 in full, region 2 to bring in magic, region 3 as a placeholder) and building
  only region 1 in M2.

## 2. Region 1 (draft for you to reshape)

The theme is a placeholder: a frontier valley with a town at its mouth and mountains
closing it off. The names and theme are yours.

| Part | Contents |
|---|---|
| Town | Trainers for Strike Calls and Swinging Sandbags, plus the new trainer from section 3. Shop, smith, inn, 3–4 rumor NPCs pointing at secrets |
| Zones | 4–5 zones, each with its own grass and forest tables: safe meadows by town, a wolf wood, marsh or hills with tougher mixes, a high pass near the guardian |
| Dungeon | A cave or ruin with random encounters, an elite at the end, a chest and a hidden shrine |
| Secrets | Hidden chests, a shrine on the overworld, one field-skill spot (e.g. a Perception check) |
| Guardian | Blocks the pass to region 2. Training XP ×2 |
| Enemies | About 6–8, each with a clear identity, not just bigger numbers: a high-DEF shell that crits help against, a fast dodger, a swarm that rewards Cleave, a fire breather, a heavy hitter that rewards Parry |

**Pacing targets.** These are checked with `tools/balance_sim.gd`, using the training
tables in `balance.md`.

| Gate | Build a player should have | Rough time |
|---|---|---|
| Meadows | Fresh hero | 0 min |
| Woods and second zone | About 2–3 training runs (Swordplay ~60) | ~10 min |
| Dungeon | Swordplay ~120, Footwork ~80, hero Lv 4 | ~30 min |
| Guardian | Swordplay ~200, several skills trained, hero Lv 6–7, gear from the region | ~60 min |

A losing try should leave the guardian at about 30–50% HP for a player who's nearly
ready, so the defeat screen (D-051) shows real progress.

- **Q3. Theme and tone of region 1?** Even one sentence would guide the names, enemies
  and NPC lines.

## 3. Skill roster

| When | Skills | Trained by |
|---|---|---|
| Start (exists) | Swordplay, Footwork | Strike Calls, Swinging Sandbags |
| Start (exists, no minigame yet) | Parry | **Proposed new minigame** (see Q5) |
| Start (exists, combat-only) | Endurance, Fire Resistance | Taking hits, fire damage |
| Region 1 (new) | A crit-damage skill (you asked for at least one) | Proposed: learned in combat from landing crits, like Endurance |
| Region 1 (new) | A crit-chance skill | Proposed: a precision minigame, found in the region 1 town |
| Later (hidden) | A luck skill | Gained some other way: opening chests, finding secrets, rare events |
| Region 2 | Magic (MATK, MDEF and casting) | Magic minigames, introduced with the region |

- **Q4. Crit skills.** Which skill raises crit damage, and how does it train? Same for crit
  chance? My proposal is in the table: crit damage learned in combat, crit chance from a minigame.
- **Q5. Which new minigame(s) in M2?** Candidates: Parry (it has none) and a precision
  game for crit chance. I suggest building one of them in M2, chosen by you, and
  bringing you three concepts for it first.

## 4. Systems M2 needs

Each of these needs your design first, so I'll bring proposals:
- **Significant skill levels** (open question): which levels count, what they unlock,
  and the extra result-screen spectacle. Region 1 is where players first reach them.
- **Levels past the 60% dodge/parry ceiling** (open question): needed once players train
  far past it. Can wait until region 2 if region 1 doesn't get there.
- **Tactics** (D-014, still a fixed default set): a simple pre-fight priority editor
  ("Cleave when 2+ enemies"). This matters more once there are several abilities.
- **Field skills** (D-012): the first one (e.g. Perception), if region 1 has a field-skill secret.

- **Q6. Which of these are in M2?** I suggest significant levels and one field skill in M2.
  Tactics and the ceiling question would come once more abilities exist.

## 5. Order of work

1. You answer Q1–Q8 (short answers are fine). I update this doc into the M2 plan.
2. Region 1 on paper: map sketch, zones and encounter tables, enemy roster with
   gimmicks, gates and pacing targets. One doc, reviewed by you before any building.
3. New enemies (data), then the maps (overworld, town, dungeon), then balance-script passes.
4. The new skill(s) and minigame (concepts first).
5. Significant levels and the field skill, if in scope.
6. A playtest by you, tuning, and then the sample maps are removed.

## Other questions

- **Q7. Remove the sample maps when region 1 replaces them, or keep them as a test area?**
  I suggest removing them. Tests use their own small maps.
- **Q8. Art in M2?** I suggest staying with placeholders, unless you want a first
  pass at a visual style once region 1 plays well.
