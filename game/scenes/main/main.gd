extends Control
## Placeholder entry scene. Shows a demo stat so we can see the pipeline working.

@onready var _label: Label = $Label


func _ready() -> void:
	var strength := Stat.new(10.0)
	strength.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 5.0, &"demo:item"))
	strength.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_MULT, 1.0, &"demo:training"))
	_label.text = "Untitled Game\n\nDemo STR: %s" % strength.get_value()
