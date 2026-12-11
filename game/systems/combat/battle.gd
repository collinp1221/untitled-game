class_name Battle
extends RefCounted
## One fight: the solo hero vs a group of enemies (D-013, D-028). Pure logic.
## - Speed timeline (D-027): each unit's next turn comes `cost / SPD` after its last.
## - The hero acts by a fixed default tactic list. Focus triggers abilities manually (D-029).
##   Focus comes from the hero's focus_regen / focus_start / focus_max stats (D-060).
## - Dodge / Parry / Riposte traits, elements and resistances, learn by doing (D-031).
## The scene calls step() once per turn (or run_to_end()) and shows the returned events.
## Event: {type: String, text: String, target: int (-1 = hero, else enemy index), ...}
## See docs/design/systems/combat.md.

const HERO := -1
## A hit taking this share of max HP counts as an ordinary (1.0) learning moment.
const ORDINARY_HIT := 0.1  # TODO(tuning)
## Focus spent to use a consumable in battle (D-037).
const ITEM_FOCUS_COST := 1  # TODO(tuning)
## Damage rolls ±25%, so fights near a hero's limit go either way (D-051).
const DAMAGE_SPREAD := 0.25  # TODO(tuning)
## Fleeing (D-062): chance = FLEE_BASE × hero SPD / fastest enemy SPD, clamped.
## Equal SPD → 50%, twice as fast → 95%, half as fast → 25%.
const FLEE_BASE := 0.5  # TODO(tuning)
const FLEE_MIN := 0.1  # TODO(tuning)
const FLEE_MAX := 0.95  # TODO(tuning)

var hero: Hero
var hero_unit: Combatant
var enemies: Array[Combatant] = []
## Fractional: each hero turn adds the focus_regen stat (D-060). Actions cost whole points.
var focus: float = 0.0
var turn_count: int = 0
## Filled in when the battle is won: {xp: float, gold: int, levels: int, items: {name: count}}
var rewards: Dictionary = {}
## False for fights that can't be fled (guardians, D-062).
var allow_flee: bool = true
## The hero tries to flee on its next turn instead of acting (D-062).
var flee_pending: bool = false

var _rng := RandomNumberGenerator.new()
var _over := false
var _won := false
var _fled := false
var _abilities: Dictionary[StringName, AbilityDef] = {}
## Learn-by-doing XP earned so far this fight. Given only on a victory (D-065).
var _pending_xp: Dictionary[StringName, float] = {}


## seed 0 = random.
func _init(p_hero: Hero, enemy_defs: Array[EnemyDef], p_seed: int = 0) -> void:
	hero = p_hero
	if p_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = p_seed
	hero_unit = Combatant.for_hero(hero)
	var counts: Dictionary[StringName, int] = {}
	for def: EnemyDef in enemy_defs:
		counts[def.id] = counts.get(def.id, 0) + 1
	var seen: Dictionary[StringName, int] = {}
	for def: EnemyDef in enemy_defs:
		var label := def.display_name
		if counts[def.id] > 1:
			label += " " + "ABCDEFGHIJ"[seen.get(def.id, 0) % 10]
			seen[def.id] = seen.get(def.id, 0) + 1
		enemies.append(Combatant.for_enemy(def, label))
	for u: Combatant in _units():
		u.next_time = _turn_delay(u, 100.0)
	focus = minf(hero_unit.stat(&"focus_start"), max_focus())


## Most Focus the hero can hold: the focus_max stat, whole points (D-060).
func max_focus() -> int:
	return floori(hero_unit.stat(&"focus_max") + 0.0001)


func is_over() -> bool:
	return _over


func won() -> bool:
	return _won


func fled() -> bool:
	return _fled


func can_flee() -> bool:
	return allow_flee and not _over


## Chance that a flee attempt works, from hero SPD vs the fastest enemy still standing.
func flee_chance() -> float:
	var fastest := 0.0
	for e: Combatant in _alive_enemies():
		fastest = maxf(fastest, e.stat(&"spd"))
	if fastest <= 0.0:
		return FLEE_MAX
	return clampf(FLEE_BASE * hero_unit.stat(&"spd") / fastest, FLEE_MIN, FLEE_MAX)


## Asks the hero to try to flee on its next turn (or cancels the request).
func request_flee(on: bool = true) -> void:
	flee_pending = on and can_flee()


## Abilities the hero can use right now ("attack" plus any unlocked by skills).
func hero_abilities() -> Array[AbilityDef]:
	var out: Array[AbilityDef] = []
	var basic := _ability(&"attack")
	if basic:
		out.append(basic)
	for id: StringName in hero.abilities.ids():
		var a := _ability(id)
		if a:
			out.append(a)
	return out


func can_use_focus(ability_id: StringName) -> bool:
	var a := _ability(ability_id)
	return not _over and a != null and focus >= a.focus_cost and (ability_id == &"attack" or hero.abilities.has(ability_id))


## Units in turn order for the next `count` turns (the timeline preview).
func preview(count: int) -> Array[Combatant]:
	var times: Dictionary[Combatant, float] = {}
	for u: Combatant in _units():
		if u.is_alive():
			times[u] = u.next_time
	var out: Array[Combatant] = []
	while out.size() < count and not times.is_empty():
		var next := _earliest(times)
		out.append(next)
		times[next] += _turn_delay(next, _expected_cost(next))
	return out


## Runs one turn of whoever is next. Returns what happened.
func step() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if _over:
		return events
	var times: Dictionary[Combatant, float] = {}
	for u: Combatant in _units():
		if u.is_alive():
			times[u] = u.next_time
	var actor := _earliest(times)
	turn_count += 1
	var cost := 100.0
	if actor.is_hero:
		focus = minf(focus + hero_unit.stat(&"focus_regen"), max_focus())
		if flee_pending:
			events.append_array(_try_flee())
		else:
			var ability := _choose_hero_ability()
			cost = ability.cost
			events.append_array(_hero_act(ability))
	else:
		events.append_array(_enemy_act(actor))
	actor.next_time += _turn_delay(actor, cost)
	events.append_array(_check_end())
	return events


## Spends Focus to use an ability right now, outside the timeline (D-029).
func use_focus(ability_id: StringName) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_use_focus(ability_id):
		return events
	var ability := _ability(ability_id)
	focus -= ability.focus_cost
	events.append(_event("focus", "Focus! Hero unleashes %s!" % ability.display_name, HERO))
	events.append_array(_hero_act(ability))
	events.append_array(_learn("spent_focus", &"", ability.focus_cost))
	events.append_array(_check_end())
	return events


func can_use_item(item_id: StringName) -> bool:
	return not _over and focus >= ITEM_FOCUS_COST and hero.inventory.count(item_id) > 0


## Spends Focus to use a consumable right now, outside the timeline (D-037).
func use_item(item_id: StringName) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_use_item(item_id):
		return events
	hero.hp = hero_unit.hp
	var healed := hero.inventory.use(item_id, hero)
	if healed < 0.0:
		return events
	focus -= ITEM_FOCUS_COST
	hero_unit.hp = hero.hp
	var def := ItemDef.load_by_id(item_id)
	var e := _event("item", "Focus! Hero uses a %s and recovers %d HP." % [def.display_name, int(healed)], HERO)
	e["heal"] = healed
	events.append(e)
	events.append_array(_learn("spent_focus", &"", ITEM_FOCUS_COST))
	return events


## Steps until the fight ends (full auto). Returns all events.
## Share of the enemies' total HP still standing (1.0 = untouched, 0.0 = all defeated).
## The defeat screen shows it, and Explorer keeps the best try per fight (D-051).
func enemy_hp_left() -> float:
	var left := 0.0
	var total := 0.0
	for e: Combatant in enemies:
		left += maxf(e.hp, 0.0)
		total += e.max_hp()
	return left / total if total > 0.0 else 0.0


func run_to_end(max_turns: int = 2000) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	while not _over and max_turns > 0:
		events.append_array(step())
		max_turns -= 1
	return events


# --- turns ------------------------------------------------------------------

## The hero's turn is a flee attempt (D-062). On a failure the turn is spent.
func _try_flee() -> Array[Dictionary]:
	flee_pending = false
	var chance := flee_chance()
	if _rng.randf() < chance:
		_over = true
		_fled = true
		return [_event("fled", "The hero escapes!", HERO)]
	return [_event("flee_failed", "The hero tries to flee, but can't get away!", HERO)]


## Default tactics (rough slice): Cleave if 2+ enemies stand, else Attack the weakest.
func _choose_hero_ability() -> AbilityDef:
	if _alive_enemies().size() >= 2 and hero.abilities.has(&"cleave") and _ability(&"cleave"):
		return _ability(&"cleave")
	return _ability(&"attack")


func _hero_act(ability: AbilityDef) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var targets: Array[Combatant] = []
	if ability.target == AbilityDef.Target.ALL:
		targets = _alive_enemies()
	else:
		var weakest := _weakest_enemy()
		if weakest:
			targets.append(weakest)
	if ability.id != &"attack":
		events.append(_event("ability", "Hero uses %s!" % ability.display_name, HERO))
	var weapon := hero.inventory.weapon()
	var type := weapon.def.attack_type if weapon else AttackDef.Type.NATURAL
	var element := weapon.def.element if weapon else &""
	for t: Combatant in targets:
		events.append_array(_hit(hero_unit, t, ability.power, type, element, ability.display_name))
	return events


func _enemy_act(actor: Combatant) -> Array[Dictionary]:
	if _should_summon(actor):
		return _summon(actor)
	var attacks := actor.enemy_def.attacks
	var attack: AttackDef = attacks[_rng.randi_range(0, attacks.size() - 1)] if not attacks.is_empty() \
			else AttackDef.make("Attack", AttackDef.Type.NATURAL)
	return _hit(actor, hero_unit, attack.power, attack.type, attack.element, attack.display_name)


func _should_summon(actor: Combatant) -> bool:
	var def := actor.enemy_def
	if def.summon_id.is_empty() or actor.summons_done >= def.summon_at.size():
		return false
	return actor.hp <= actor.max_hp() * def.summon_at[actor.summons_done]


## The actor's turn calls in allies (D-058). They join the timeline a normal turn later.
func _summon(actor: Combatant) -> Array[Dictionary]:
	actor.summons_done += 1
	var def := EnemyDef.load_by_id(actor.enemy_def.summon_id)
	if def == null:
		push_error("Unknown summon: %s" % actor.enemy_def.summon_id)
		return []
	var same := 0
	for e: Combatant in enemies:
		if e.enemy_def.id == def.id:
			same += 1
	var names: PackedStringArray = []
	for i in actor.enemy_def.summon_count:
		var label := def.display_name
		if same + actor.enemy_def.summon_count > 1:
			label += " " + "ABCDEFGHIJKLMNOPQRSTUVWXYZ"[(same + i) % 26]
		var u := Combatant.for_enemy(def, label)
		u.next_time = actor.next_time + _turn_delay(u, 100.0)
		enemies.append(u)
		names.append(label)
	return [_event("summon", "%s calls in %s!" % [actor.display_name, ", ".join(names)], _index_of(actor))]


## One attack from `attacker` on `target`: dodge, then parry (+ riposte), then damage.
func _hit(attacker: Combatant, target: Combatant, power: float, type: AttackDef.Type,
		element: StringName, attack_name: String) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var what := "%s's %s" % [attacker.display_name, attack_name]
	var ti := _index_of(target)
	if type != AttackDef.Type.MAGIC and _has_defense(target, &"dodge") \
			and _rng.randf() < target.stat(&"dodge_chance"):
		events.append(_event("dodge", "%s dodges %s!" % [target.display_name, what], ti))
		if target.is_hero:
			events.append_array(_learn("dodged", element, 1.0))
		return events
	if type == AttackDef.Type.WEAPON and _has_defense(target, &"parry") \
			and _rng.randf() < target.stat(&"parry_chance"):
		events.append(_event("parry", "%s parries %s!" % [target.display_name, what], ti))
		if target.is_hero:
			events.append_array(_learn("parried", element, 1.0))
			# Steady Guard (Parry 50, D-079): a parry steadies you, giving Focus.
			var steady := hero_unit.stat(&"parry_focus")
			if steady > 0.0:
				focus = minf(focus + steady, max_focus())
			if hero.traits.has(&"riposte") and attacker.is_alive():
				events.append(_event("riposte", "Riposte!", HERO))
				var w := hero.inventory.weapon()
				events.append_array(_hit(hero_unit, attacker, 1.0, AttackDef.Type.WEAPON,
					w.def.element if w else &"", "riposte"))
		return events
	var damage := _damage(attacker, target, power, element, type == AttackDef.Type.MAGIC)
	# A critical hit: chance from the attacker's crit_chance stat (D-051), extra damage
	# from its crit_damage stat (1.0 = +100%, so x2) (D-052).
	var crit := damage > 0.0 and _rng.randf() < attacker.stat(&"crit_chance")
	if crit:
		damage *= 1.0 + attacker.stat(&"crit_damage")
	if damage < 0.0:
		# Resistance above 100%: the element heals instead (D-038).
		var healed := minf(-damage, target.max_hp() - target.hp)
		target.hp += healed
		var absorb := _event("absorb", "%s absorbs %s's %s and recovers %d HP!" % [
			target.display_name, attacker.display_name, element, int(healed)], ti)
		absorb["heal"] = healed
		events.append(absorb)
		return events
	target.hp = maxf(target.hp - damage, 0.0)
	var hit_text := "%s hits %s for %d." % [what, target.display_name, int(damage)]
	if not element.is_empty():
		hit_text = "%s hits %s for %d %s damage." % [what, target.display_name, int(damage), element]
	if crit:
		hit_text = "Critical! " + hit_text
	var hit := _event("hit", hit_text, ti)
	hit["damage"] = damage
	hit["crit"] = crit
	hit["element"] = element
	events.append(hit)
	if target.is_hero:
		events.append_array(_learn("took_damage", element, _significance(damage, target)))
	elif attacker.is_hero:
		events.append_array(_learn("dealt_damage", element, _significance(damage, target)))
	if not target.is_alive():
		events.append(_event("defeated", "%s is defeated!" % target.display_name, ti))
	return events


## Ratio damage: ATK × power × ATK/(ATK+DEF) × ±DAMAGE_SPREAD, then × (1 − resist) for elements.
## Magic attacks use MATK and MDEF instead of ATK and DEF (D-053).
## Works the same at any scale (Disgaea-style numbers). TODO(tuning)
## resist < 0 = weakness (more damage), 1 = immune, > 1 = absorbs: returns a negative
## number, the HP the target heals (D-038).
func _damage(attacker: Combatant, target: Combatant, power: float, element: StringName,
		magic: bool = false) -> float:
	var atk := attacker.stat(&"matk" if magic else &"atk")
	var def := target.stat(&"mdef" if magic else &"def")
	var dmg := atk * power * atk / maxf(atk + def, 0.001) * _rng.randf_range(1.0 - DAMAGE_SPREAD, 1.0 + DAMAGE_SPREAD)
	var resist := 0.0
	if not element.is_empty():
		resist = target.stat(StringName("%s_resist" % element))
		dmg *= 1.0 - resist
	if resist > 1.0:
		return -maxf(roundf(-dmg), 1.0)
	if resist == 1.0:
		return 0.0
	return maxf(roundf(dmg), 1.0)


func _check_end() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	hero.hp = hero_unit.hp
	if _over:
		return events
	if not hero_unit.is_alive():
		_over = true
		events.append(_event("defeat", "The hero falls...", HERO))
	elif _alive_enemies().is_empty():
		_over = true
		_won = true
		events.append_array(_give_rewards())
	return events


func _give_rewards() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var xp := 0.0
	var gold := 0
	var enemy_hp := 0.0
	for e: Combatant in enemies:
		xp += e.enemy_def.xp
		gold += _rng.randi_range(e.enemy_def.gold_min, maxi(e.enemy_def.gold_min, e.enemy_def.gold_max))
		enemy_hp += e.max_hp()
	var levels := hero.add_combat_xp(xp)
	hero_unit.hp = hero.hp  # leveling up raises current HP too
	var items: Dictionary[String, int] = {}
	for e: Combatant in enemies:
		for drop: DropDef in e.enemy_def.drops:
			var def := ItemDef.load_by_id(drop.item_id)
			if def and _rng.randf() < drop.chance:
				hero.inventory.add(def, drop.count)
				items[def.display_name] = items.get(def.display_name, 0) + drop.count
	rewards = {"xp": xp, "gold": gold, "levels": levels, "items": items}
	events.append(_event("victory", "Victory! +%d XP, +%d gold." % [int(xp), gold], HERO))
	if not items.is_empty():
		var parts: PackedStringArray = []
		for item_name: String in items:
			parts.append("%s ×%d" % [item_name, items[item_name]] if items[item_name] > 1 else item_name)
		events.append(_event("loot", "Found: %s." % ", ".join(parts), HERO))
	if levels > 0:
		events.append(_event("level_up", "Hero reached level %d!" % hero.level, HERO))
	var fight_size := clampf(enemy_hp / maxf(hero.max_hp(), 1.0), 0.5, 3.0)  # TODO(tuning)
	events.append_array(_learn("won_fight", &"", fight_size))
	events.append_array(_apply_learning())
	# Recovery (Endurance 50, D-079): heal a share of max HP after a won fight.
	var heal := minf(hero_unit.stat(&"victory_heal") * hero_unit.max_hp(), hero_unit.max_hp() - hero_unit.hp)
	if heal >= 1.0:
		hero_unit.hp += heal
		hero.hp = hero_unit.hp
		events.append(_event("heal", "Recovery: +%d HP." % int(heal), HERO))
	return events


# --- helpers ------------------------------------------------------------------

## Rolls learn-by-doing XP and holds it until the fight is won (D-065). No events yet.
func _learn(event: String, element: StringName, significance: float) -> Array[Dictionary]:
	var rolled := CombatLearning.roll(hero, event, element, significance, _rng)
	for id: StringName in rolled:
		_pending_xp[id] = _pending_xp.get(id, 0.0) + rolled[id]
	return []


## On a victory: gives the held skill XP and reports discoveries and level-ups.
func _apply_learning() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var results := CombatLearning.apply(hero, _pending_xp)
	_pending_xp = {}
	hero_unit.hp = hero.hp  # Endurance levels raise current HP too
	for r: Dictionary in results:
		if not String(r["text"]).is_empty():
			var e := _event("learn", r["text"], HERO)
			e["skill"] = r["skill"]
			events.append(e)
	return events


## How big a moment a hit was, for learning: 1.0 = a hit of ORDINARY_HIT of max HP.
func _significance(damage: float, target: Combatant) -> float:
	return clampf(damage / maxf(target.max_hp(), 1.0) / ORDINARY_HIT, 0.2, 5.0)  # TODO(tuning)


## The hero needs the trait to dodge/parry. Enemies only need the stat.
func _has_defense(target: Combatant, trait_id: StringName) -> bool:
	return hero.traits.has(trait_id) if target.is_hero else true


func _turn_delay(u: Combatant, cost: float) -> float:
	return cost / maxf(u.stat(&"spd"), 1.0)


func _expected_cost(u: Combatant) -> float:
	return _choose_hero_ability().cost if u.is_hero else 100.0


## Earliest next turn. Ties go to the hero, then to the earlier enemy.
func _earliest(times: Dictionary[Combatant, float]) -> Combatant:
	var best: Combatant = null
	for u: Combatant in times:
		if best == null or times[u] < times[best] - 0.000001:
			best = u
	return best


func _units() -> Array[Combatant]:
	var out: Array[Combatant] = [hero_unit]
	out.append_array(enemies)
	return out


func _alive_enemies() -> Array[Combatant]:
	var out: Array[Combatant] = []
	for e: Combatant in enemies:
		if e.is_alive():
			out.append(e)
	return out


func _weakest_enemy() -> Combatant:
	var best: Combatant = null
	for e: Combatant in _alive_enemies():
		if best == null or e.hp < best.hp:
			best = e
	return best


func _index_of(u: Combatant) -> int:
	return HERO if u.is_hero else enemies.find(u)


func _ability(id: StringName) -> AbilityDef:
	if not _abilities.has(id):
		_abilities[id] = AbilityDef.load_by_id(id)
	return _abilities[id]


func _event(type: String, text: String, target: int) -> Dictionary:
	return {"type": type, "text": text, "target": target}
