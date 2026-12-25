# item_database.gd (Autoload)
extends Node

var _items: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_load_all_items("res://StraysparkInventorySystem/data/items/")

func _load_all_items(path: String) -> void:
	var dir = DirAccess.open(path)
	if dir == null:
		push_error("Failed to open item directory: %s" % path)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		var full_path = path.path_join(file_name)
		
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_all_items(full_path)
		elif file_name.ends_with(".tres") or file_name.ends_with(".res"):
			var resource = load(full_path)
			if resource is ItemData:
				if resource.id == &"":
					push_warning("Item at %s has no ID, skipping" % full_path)
				elif _items.has(resource.id):
					push_warning("Duplicate item ID: %s at %s" % [resource.id, full_path])
				else:
					_items[resource.id] = resource
		
		file_name = dir.get_next()
	
	dir.list_dir_end()

func get_item(id: StringName) -> ItemData:
	if _items.has(id):
		return _items[id]
	push_error("Item not found: %s" % id)
	return null

func get_all_items() -> Array[ItemData]:
	var result: Array[ItemData] = []
	for item in _items.values():
		result.append(item)
	return result
