# Combat rework (M2): read, react, plan

**Status:** Idea (proposal for review, 2026-12-10). Nothing here is agreed yet.
Changes [combat.md](combat.md) once agreed. The auto-battle + Focus core (D-014, D-029)
stays: the user liked it, and this gives it more to work with.

## Why combat feels flat

- **There's almost nothing to decide.** For most of region 1 the hero has Attack, and Focus only
  makes it happen sooner. Cleave arrives at Swordplay 250, right at the boss (D-080).
- **There's nothing to react to.** Enemies attack at random, and nothing warns you a big hit
  is coming. So the best time to spend Focus is "whenever it's full".
- **Enemies all play alike.** A Shellback is a slow wall of HP and a wolf a fast one. Their
  differences ask nothing of you.
- **The turn order is shown but doesn't matter.** Nothing you do can move a turn.

User's direction (2026-12-10): develop all four answers below.

## 1. Telegraphs: big attacks wind up

- An `AttackDef` can be a **heavy attack** (`windup = true`, plus a windup line). An enemy
  that picks it spends its turn **winding up**:
  - the log says "The Bristleback lowers its tusks…";
  - its next turn on the timeline gets a red **!**;
  - on that turn the heavy attack lands (about 2–2.5× power, TODO(tuning)).
- That gives the player a full turn's warning. It's the moment to hold Focus for and spend
  it on.
- Enemies pick heavy attacks by weight like other attacks, and never twice in a row.

## 2. Reactions: defensive Focus actions

Used like today's Focus abilities: they take effect immediately, outside the timeline.

| Action | From | Focus | Effect (until the next enemy attack on the hero resolves) |
|---|---|---|---|
| **Guard** | Parry, level 1 | 1 | That hit deals −60% damage. A weapon hit is parried outright, and Riposte can trigger |
| **Sidestep** | Footwork, level 1 | 1 | That hit is dodged for sure (not magic) |

Guard and Sidestep give Parry and Footwork an active side. They also make a heavy attack a
choice: block it, dodge it, or race it down.

## 3. More abilities, earlier

Each combat skill gives a Focus ability at **level 1**, and more on its ranks (D-080), so
training adds options as well as numbers:

| Skill | Level 1 | Novice (50) | Apprentice (100) | Journeyman (250) |
|---|---|---|---|---|
| Swordplay | **Power Strike** (Focus 2: power 2.0, **staggers**) | | **Cleave** (moved from 250) | *idea:* Flurry (3 hits ×0.6) |
| Footwork | **Sidestep** | Light Step | *idea:* Quick Step (your next turn comes now) | |
| Parry | **Guard** | Steady Guard | | Riposte |

Basic Attack stays (Focus 1: act now). Composure keeps feeding Focus itself.

## 4. Enemy mechanics and the turn order

### Statuses (new, small)
A status is a named effect on a combatant with a duration in turns. Numeric statuses are
**stat modifiers with a source** (pipeline rule 2), for example `status:enraged`. The few
statuses region 1 needs:

| Status | Effect |
|---|---|
| **Winding up** | Next turn is the heavy attack (shown as **!**) |
| **Staggered** | Pushed back on the turn order (delay +50% of a turn) |
| **Shelled** | Takes 25% damage until a hit of power ≥ 2 cracks the shell (2 turns) |
| **Enraged** | +50% SPD (below a HP share) |
| **Guarding / Sidestepping** | The hero's reactions above |

**Stagger** makes the turn order matter. Power Strike on a winding-up enemy pushes its heavy
hit back, buying you another turn.

### Region 1 roster (proposed)
| Enemy | Mechanic |
|---|---|
| Bristleback | **Charge** (heavy, telegraphed) |
| Shellback | **Shell**: Shelled at the start of a fight and again after it's cracked for 2 turns. Power Strike cracks it |
| Sporeling | Swarms (no change). Cleave at 100 is the answer |
| Alpha Wolf | **Savage Maul** becomes heavy and telegraphed. **Enraged** below 50% HP |
| Cinderhide | **Ember Breath** (fire, heavy, telegraphed). Enraged below 30% |
| Rootwarden | **Root Slam** (heavy, telegraphed). Its summons get a windup line too ("The roots stir…") |
| Slime, bat, wolf | Unchanged: the easy baseline |

## 5. Tactics editor

D-014's agreed planning layer, finally built: an ordered list of rules the hero follows on
its own turns, edited from the status screen.
- **Conditions:** enemy count, own HP %, target HP %, **an enemy is winding up**, Focus ≥ N.
- **Actions:** Attack, any unlocked ability, Guard, Sidestep, a potion.
- **Targets:** lowest HP, highest ATK, winding-up enemy, first.
- Rules may **spend Focus** (proposed). That makes full auto real ("if an enemy is winding
  up and Focus ≥ 1 → Guard"), and leaves the player's edge in timing it by hand. Default
  rules ship with the game, and the player unlocks more rule slots over time (later).

## Order of work

1. Statuses, telegraphs, Guard, Sidestep and Power Strike (the core read-and-react loop),
   with the Bristleback's Charge to test it. Then a playtest of the feel.
2. Enemy mechanics for the rest of the roster, stagger, Cleave at 100, and a balance pass.
3. The tactics editor.

Each step gets tests, a balance-script check and an update to `combat.md`.

## Interactions

- **Skills:** new `AbilityUnlock`s at level 1 and on ranks. Cleave moves to 100.
- **Balance:** reactions and earlier abilities make fights easier when played well. Heavy
  attacks and mechanics make them harder when ignored. The balance script plays auto
  battle, so it needs default tactics that use the new actions.
- **XP:** Guard and Sidestep fire `parried`/`dodged` events as usual. Spending Focus still
  trains Composure.
- **Other skills (next discussion):** new combat and exploration skills can hook into
  statuses and heavy attacks (e.g. a skill learned by blocking heavy hits).

## Open questions (for the user)

- **CR1.** Should a windup spend the enemy's turn, giving a full turn's warning (proposed),
  or happen as a free announcement one turn before the hit?
- **CR2.** Guard (−60%, parries weapons) and Sidestep (sure dodge) at 1 Focus each: right
  strength and cost?
- **CR3.** Should every combat skill give an ability at level 1 (proposed), or the first at Novice (50)?
- **CR4.** Should Cleave move from 250 to Apprentice (100)?
- **CR5.** Should tactics rules be allowed to spend Focus (proposed), or should Focus stay
  manual-only?
- **CR6.** Is the region 1 enemy mechanics list right? Should any enemy stay simple, or get
  something else?
