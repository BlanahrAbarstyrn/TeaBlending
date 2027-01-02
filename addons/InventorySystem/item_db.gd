class_name ItemDB
extends RefCounted
## In-memory catalog of ItemData definitions keyed by StringName for testing and initialization
## Use Resource .tres files to flesh out project-specific items

static var _items: Dictionary = {}
static var _initialized: bool = false

static func _ensure_initialized() -> void:
	if _initialized:
		return
	_initialized = true
	_items.clear()
	_register_built_in_items()

static func _register_built_in_items() -> void:
	var defaults: Array[ItemData] = [
		ItemData.new(
			&"wood",
			"Wood",
			"Sturdy timber planks for building and crafting.",
			64,
			Color(0.58, 0.37, 0.20, 1.0)
		),
		ItemData.new(
			&"stone",
			"Stone",
			"Rough quarried stone blocks.",
			64,
			Color(0.52, 0.54, 0.58, 1.0)
		),
		ItemData.new(
			&"apple",
			"Apple",
			"Crisp orchard apple that restores a bit of health.",
			16,
			Color(0.82, 0.22, 0.22, 1.0)
		),
		ItemData.new(
			&"potion",
			"Health Potion",
			"Alchemical tonic for quick recover in combat.",
			5,
			Color(0.76, 0.20, 0.68, 1.0)
		),
		ItemData.new(
			&"sword",
			"Iron Sword",
			"Balanced steel blade for close combat.",
			1,
			Color(0.32, 0.58, 0.82, 1.0)
			),
		ItemData.new(
			&"torch",
			"Torch",
			"Pitch-soaked torch that lights dark passages.",
			32,
			Color(0.92, 0.62, 0.16, 1.0)
		),
	]
	for item: ItemData in defaults:
		_items[item.id] = item

## Restores the database to the built-in default item definitions.
static func reset_defaults() -> void:
	_initialized = false
	_ensure_initialized()

## Registers or replaces an item definition by its id.
static func register_item(item: ItemData) -> bool:
	_ensure_initialized()
	if item == null or item.id == &"":
		return false
	_items[item.id] = item
	return true

## Returns ItemData matching id, or null if not found.
static func get_item(id: StringName) -> ItemData:
	_ensure_initialized()
	if not _items.has(id):
		return null
	return _items[id] as ItemData

## Returns true if an item with the given id exists in the database.
static func has_item(id: StringName) -> bool:
	_ensure_initialized()
	return _items.has(id)

## Returns a shallow copy of the id -> ItemData dictionary.
static func get_all_items() -> Dictionary:
	_ensure_initialized()
	return _items.duplicate()

## Returns all registered item ids in deterministic alphabetic order.
static func get_item_ids() -> Array[StringName]:
	_ensure_initialized()
	var ids: Array[StringName] = []
	for key: Variant in _items.keys():
		ids.append(key as StringName)
	# StringName default comparison is point-based in Godot 4; compare as String for alphabetical order.
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return ids

## Returns a randomly chosen ItemData from the database, or null if empty
static func get_random_item() -> ItemData:
	_ensure_initialized()
	var ids: Array[StringName] = get_item_ids()
	if ids.is_empty():
		return null
	var picked_id: StringName = ids[randi() % ids.size()]
	return _items[picked_id] as ItemData
