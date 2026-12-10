class_name SkillEffect
extends Resource
## Base class for something a skill grants (D-015, D-016). Subclasses:
## StatGrant (numeric bonus), TraitUnlock (passive behavior), AbilityUnlock (active action).
## Field use needs no effect: exploration reads skill levels directly.
## See docs/design/systems/skills.md.

## The effect is active once the skill reaches this level.
@export var min_level: int = 1


func is_active(level: int) -> bool:
	return level >= min_level


## Applies this effect to `hero` for a skill at `level`. Everything applied must be
## tagged with `source`, so Hero.clear_source() can undo it.
func apply(_hero: Hero, _level: int, _source: StringName) -> void:
	push_error("%s must override apply()" % get_script().resource_path)
