class_name ShopDef
extends Resource
## A shop's stock (D-035). Data: game/data/shops/<id>.tres. Prices are each item's value.

const DIR := "res://data/shops"

@export var id: StringName
@export var display_name: String = "Shop"
@export var stock: Array[ItemDef] = []


static func load_by_id(p_id: StringName) -> ShopDef:
	var path := DIR.path_join(String(p_id) + ".tres")
	return load(path) as ShopDef if ResourceLoader.exists(path) else null
