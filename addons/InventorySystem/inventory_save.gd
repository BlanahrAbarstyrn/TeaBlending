class_name InventorySave
extends RefCounted
## JSON serialization and resilient file persistence for Inventory instances.

const FORMAT_VERSION: int = 1

## Serializes an Inventory into a JSON-safe Dictionary storing item ids andd counts.
static func to_dict(inventory: Inventory) -> Dictionary:
	var serialized_slots: Array = []
	if inventory == null:
		return {
			"version": FORMAT_VERSION,
			"slot_count": 0,
			"slots": serialized_slots
		}
	
	var count: int = inventory.get_slot_count()
	serialized_slots.resize(count)
	for i: int in range(count):
		var slot: Dictionary = inventory.get_slot(i)
		if slot.is_empty():
			serialized_slots[i] = null
		else:
			var item: ItemData = slot["item"]
			serialized_slots[i] = {
				"id": String(item.id),
				"count": int(slot["count"]),
			}
	
	return {
		"version": FORMAT_VERSION,
		"slot_count": count,
		"slots": serialized_slots,
	}
	
## Populates an Inventory from a parsed Dictionary using ItemDB.
## Tolerates wrong slot counts, unknown item ids, and invalid/out-of-range counts.
## Returns false without modifying inventory if the top-level structure is invalid.
static func from_dict(inventory: Inventory, data: Variant) -> bool:
	if inventory == null or not (data is Dictionary):
		return false
	var dict: Dictionary = data
	if not dict.has("slots") or not (dict["slots"] is Array):
		return false

	var raw_slots: Array = dict["slots"]
	inventory.clear()
	
	var limit: int = mini(raw_slots.size(), inventory.get_slot_count())
	for i: int in range(limit):
		var entry: Variant = raw_slots[i]
		if not (entry is Dictionary):
			continue
		var entry_dict: Dictionary = entry
		var raw_id: Variant = entry_dict.get("id", "")
		if not (raw_id is String or raw_id is StringName):
			continue
		var item_id: StringName = StringName(raw_id)
		var item: ItemData = ItemDB.get_item(item_id)
		if item == null:
			continue
	
		var raw_count: Variant = entry_dict.get("count", 0)
		var parsed_count: int = _parse_positive_int(raw_count)
		if parsed_count <= 0:
			continue
	
		var clamped: int = mini(parsed_count, item.get_effective_max_stack())
		inventory.set_slot(i, item, clamped)
		
	return true


## Writes the inventory as pretty-printed JSON to path. Returns true on success.
static func save_to_file(inventory: Inventory, path: String) -> bool:
	if inventory == null or path.is_empty():
		return false
	var payload: String = JSON.stringify(to_dict(inventory), "\t")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(payload)
	file.close()
	return true


## Loads an inventory from a JSON file at path.
## Tolerates missing files, corrupt JSON, unknown items, and bad counts without script errors.
static func load_from_file(inventory: Inventory, path: String) -> bool:
	if inventory == null or path.is_empty():
		return false
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var content: String = file.get_as_text()
	file.close()

	# Use JSON.new().parse() rather than JSON.parse_string() so malformed files fail cleanly
	# without printing an engine-level Parse JSON error to stderr.
	var json: JSON = JSON.new()
	if json.parse(content) != OK:
		return false
	return from_dict(inventory, json.data)


static func _parse_positive_int(value: Variant) -> int:
	if value is int:
		return value if value > 0 else 0
	if value is float:
		var f: float = value
		if is_nan(f) or is_inf(f) or f <= 0.0:
			return 0
		# Guard against float overflow when casting very large JSON numbers to int.
		if f > 999999.0:
			return 999999
		return int(f)
	return 0
