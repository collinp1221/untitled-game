class_name AttackDef
extends Resource
## One attack an enemy can use. The type decides which defensive traits apply:
## Dodge works on non-magic attacks, Parry only on weapon attacks.

enum Type { WEAPON, NATURAL, MAGIC }

@export var display_name: String = "Attack"
@export var type: Type = Type.NATURAL
## &"" = no element. Otherwise e.g. &"fire": reduced by the target's "fire_resist" stat.
@export var element: StringName = &""
@export var power: float = 1.0


static func make(p_name: String, p_type: Type, p_power: float = 1.0, p_element: StringName = &"") -> AttackDef:
	var a := AttackDef.new()
	a.display_name = p_name
	a.type = p_type
	a.power = p_power
	a.element = p_element
	return a
