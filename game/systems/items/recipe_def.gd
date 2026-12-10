class_name RecipeDef
extends Resource
## Crafting at the smith (D-035): materials + gold → an item. Data: game/data/recipes/<id>.tres.

const DIR := "res://data/recipes"

@export var id: StringName
@export var output: ItemDef
## Material item id → count.
@export var inputs: Dictionary[StringName, int] = {}
@export var gold: int = 0


static func load_all() -> Array[RecipeDef]:
	var out: Array[RecipeDef] = []
	for file: String in DirAccess.get_files_at(DIR):
		if file.ends_with(".tres"):
			out.append(load(DIR.path_join(file)) as RecipeDef)
	return out
