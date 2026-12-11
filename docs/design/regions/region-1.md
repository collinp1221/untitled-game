# Region 1: the starter valley

**Status:** Agreed (D-057, D-058) and built (2026-12-10, D-059), not yet playtested. Maps:
`game/data/maps/overworld.map` (Greenhollow), `ashford.map`, `dripstone_hollow.map`,
`greyfang_caverns.map`.

**Built differences from the draft:** the Perception spot waits for the Perception skill.
The Lone Spire is a sign by a ruined tower; it isn't visible from afar through the fog yet.
The townsfolk lines (Bran, the innkeeper, rumor NPCs) are placeholder text. The road past
the Rootwarden ends at a sign: region 2 isn't built. Every
number is a target to be checked with the balance script once built. The user will give
a second opinion on the layout after playing it.

## Review answers (D-057)

| # | Answer |
|---|---|
| R1 Layout | Good; revisit after a playthrough |
| R2 Who found the hero | **The trainer: a grizzled mentor figure** |
| R3 Enemies | A good start |
| R4 Guardian summons adds | Yes, worth trying |
| R5 Caves | **Two caves** |
| R6 60–75 min to the guardian | What the user had in mind |
| R7 Items | Today's items are placeholders; items get reworked later |
| R8 Names | Claude proposes (below) |

## Brief (from the user, D-055, D-056)

A classic RPG starter area: a small starter town with people to talk to, plains, woods
and some caves. The hero wakes up in the town with no memories. The intro sequence
itself comes in a later wave; region 1 only needs to be a place where that story can start.

## Shape

Greenhollow, a valley about 60×45 tiles, the first part of the continuous overworld (D-055). The town
sits in the south by the river. The land opens north and west, and mountains close the
valley on every side but one: a pass in the north-east, held by the guardian. Past the
pass is region 2, sealed until it's built.

```
 ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ G ^^^^^^
 ^   HILLS (d)            ^^^^^      HIGH PASS (e)   =   ^  →  region 2
 ^   shellbacks, boars    ^ C2 ^   ===================   ^    (sealed)
 ^       ::: ruin ::        ^^^^^    =                    ^
 ^"""""""""""""          =========== =                    ^
 ^" DEEP WOOD (c) "      =    PLAINS (b)                  ^
 ^" wolves, sporeling    =    boars, bats    ~~~ river    ^
 ^" swarms        "      =                  ~~            ^
 ^"""""   C1  """""      =                 ~~             ^
 ^          MEADOWS (a)  =                ~~   $ hidden   ^
 ^          slimes, bats [TOWN]==========~~=bridge        ^
 ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
```

Roads are safe (D-054). They link the town to every zone and to both caves, so a player
can always walk home without fights.

- **R1. Does this layout work, or do you picture the valley differently?**

## Town: Ashford

Small: about 20×16 tiles.
- **The mentor, Old Brannoch ("Bran") (D-057):** a grizzled trainer who found the hero and runs the training.
- **Inn:** where the hero wakes (the spawn). Rest, and the place you wake after a defeat.
- **Trainers:** Strike Calls (Swordplay), Swinging Sandbags (Footwork), and the new
  **Parry** trainer (M2).
- **Shop** (starter gear, potions) and **smith** (upgrades).
- **4–6 townsfolk:** the innkeeper who found you, plus rumor NPCs. Each rumor points at a
  real secret ("the old shrine in the deep wood", "something glints under the bridge").
  Nobody knows who you are; the story hooks stay light until the intro is written.


## Zones and encounters

Rates as now (D-054): 5% per step on grass, 8% in forest, 6 grace steps. Every zone has its
own grass and forest tables.

| Zone | Where | Grass | Forest | Danger |
|---|---|---|---|---|
| a Meadows | Around town | slime, bat, slime+bat | bat, wolf | Fresh hero |
| b Plains | East and north of town | boar, bat+bat, slime+boar | wolf, wolf+bat | After 1–2 training runs |
| c Deep wood | West | wolf, sporeling ×3 | wolf+wolf, sporeling ×4, wolf+sporeling ×2 | After 2–4 runs |
| d Hills | North-west | shellback, boar+boar, shellback+bat | (few trees) | Mid region |
| e High pass | Before the guardian | wolf+wolf+bat, shellback+boar, sporeling ×5 | — | Late region |

## Enemies

**Resistances stay low in region 1 (D-061):** at most about 25%, so elemental attacks
still clearly work (Ember Bat 20% fire, Cinderhide 25%). Weaknesses are fine (Slime −50% fire).

Each enemy should ask for a different answer, so different skills pay off. Stats are rough
targets around the current sample enemies.

| Enemy | Identity | Rewards | Notes |
|---|---|---|---|
| Slime *(exists)* | Weak, slow, weak to fire | Anything | First fights |
| Bat *(exists)* | Fast, dodges 10% | SPD, crits later | Annoying, low HP |
| Wolf *(exists)* | Fast, hits often | Footwork (dodge), Endurance | Comes in pairs in the woods |
| Bristleback *(new, boar)* | Slow, very heavy single hits | **Parry** (a parried big hit is a big swing) | The first enemy that makes the Parry minigame feel needed |
| Sporeling *(new)* | Tiny, comes in swarms of 3–5 | **Cleave** (Swordplay 200) | Many weak targets; single-target fights drag |
| Shellback *(new)* | High DEF, low SPD | High ATK; crits later | Teaches "train ATK up" |
| Alpha Wolf *(new, D-064)* | Leads the elite pack in the plains nook (with two wolves) | Training: a mid-region target | Placeholder name |
| Ember bat *(exists)* | Fire breath | Fire Resistance | Caves only |
| Cinderhide *(new, cave 2 elite)* | Tough, mixes hits and fire | Everything so far | End of cave 2, guards a chest |

**Guardian: the Rootwarden** (at Wardens' Gap): slow, heavy slams that reward Parry, and it calls in
two sporelings mid-fight, which rewards Cleave. Beating it: training XP ×2 (D-047) and the
pass opens.

- **R3. Is this enemy list the right flavor for a classic starter area?** (Swap, rename or cut any.)
- **R4. Should the guardian summon adds?** It's a new combat behavior (small, but new).

## Caves

| Cave | Where | Contents |
|---|---|---|
| C1: Dripstone Hollow | Edge of the deep wood | Bats and ember bats, a chest, and a **hidden shrine** (Footwork ×2) |
| C2: Greyfang Caverns | Hills, toward the pass | Bigger: random encounters, the cave elite at the end guarding a chest (gear), a shrine (Parry ×2) |

- **R5. Two caves, or one bigger dungeon?**

## Secrets (about one per 10×10 tiles, D-026)

| Secret | Where | Found by |
|---|---|---|
| Hidden chest | Under the bridge | Searching (a rumor points there) |
| Overworld shrine (Swordplay ×2) | A clearing in the deep wood | Searching |
| Hidden chest (duelist's ring or similar) | Meadows corner | Searching |
| Ruin with a chest | Hills | Walking in; an elite guards it |
| **Perception spot** | Somewhere off-path in the hills | Only with Perception ≥ N (the M2 field skill) |
| Landmark | The Lone Spire, a ruined tower visible from town | Pulls the player north |

## Pacing targets

The gates are the builds a player should have, taken from the training tables in
[../balance.md](../balance.md) (a good tier 7 run is about 250 XP).

| Point | Build | Rough time |
|---|---|---|
| Meadows | Fresh hero | 0 min |
| Plains, deep wood edge | Swordplay ~50, Footwork ~30 | ~10 min |
| Deep wood, C1, hills | Swordplay ~120, Footwork ~80, Parry ~40, hero Lv 4 | ~30 min |
| C2 and its elite | Swordplay ~170, Parry ~80, a shrine or two, cave gear | ~45 min |
| Guardian | Swordplay ~200 (Cleave), Parry ~100, Footwork ~120, hero Lv 6–7 | ~60–75 min |

A player who is nearly ready should lose to the guardian with it at about 30–50% HP, so
the defeat screen shows real progress (D-051).

- **R6. Does 60–75 minutes to the guardian feel right for the starter region?**

## Gear

The shop sells the starter tier (wooden and iron sword, leather armor, padded vest,
potions). Drops and chests add the next tier (an ember blade or charm from the caves, the
duelist's ring from a secret). New items are added only where an enemy or secret needs them.

- **R7. Fine to mostly reuse today's items for region 1?** New ones would come with region 2.

## Field skill: Perception (detail comes later)

The rough idea, for the separate proposal: Perception is learned by doing (searching and
finding secrets). Some hidden things then appear on their own when you walk near them,
and the special spot above can't be found at all below its level.

- **R8. Names:** any wishes for the town, the valley or the guardian, or should I propose some?

## Names (D-058)

Valley **Greenhollow**, town **Ashford**, mentor **Old Brannoch** ("Bran"), guardian **the
Rootwarden**, the pass **Wardens' Gap**, cave 1 **Dripstone Hollow**, cave 2 **Greyfang
Caverns**, its elite **Cinderhide**, the boar **Bristleback**, landmark **the Lone Spire**.

## Measured (2026-12-10, balance script, auto battle with no gear, Focus or potions)

| Build (Lv / Swordplay / Footwork / Parry) | Result |
|---|---|
| Fresh hero | Wins meadow groups and single Sporeling swarms; Bristleback or Shellback alone ~50%; loses wolf pairs (2%) |
| 2 / 50 / 30 / 0 | Wins the plains and deep wood; loses the hills pairs (Bristleback ×2: 1%) |
| 4 / 120 / 80 / 40 | Wins the hills; Cinderhide 5% (losses leave it at 16%); Rootwarden 0% (59% left) |
| 5 / 150 / 80 / 60 | Cinderhide 95%; Rootwarden 0% (45% left) |
| 6 / 180 / 100 / 90 | Rootwarden 0%, losses leave it at 21% |
| 6 / 200 / 120 / 100 | Rootwarden 54% (Cleave at Swordplay 200 handles its sporelings) |
| 7 / 200 / 120 / 100 | Rootwarden 93% |

Elite pack (Alpha Wolf + 2 wolves, D-064): 0% at 2/50/30/0, 0% at 3/90/60/20 (losses leave it
at 45%), 55% at 4/120/80/40.

Gear, potions and Focus make real fights easier than these numbers.
