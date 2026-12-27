# save_system.gd (Autoload)
extends Node

const SAVE_PATH = "user://save/"

func save_inventory(inventory: Inventory, filename: String = "inventory.json") -> void:
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("save"):
		dir.make_dir("save")
	
	var save_data = {
		"version": 1,
		"max_slots": inventory.max_slots,
		#"max_weight": inventory.max_weight,
		"slots": []
	}
	
	for slot in inventory.slots:
		if slot.is_empty():
			save_data.slots.append({"empty": true})
		else:
			save_data.slots.append({
				"item_id": str(slot.item.id),
				"quantity": slot.quantity
			})
	
	var json_string = JSON.stringify(save_data, "  ")
	var file = FileAccess.open(SAVE_PATH + filename, FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		file.close()
	else:
		push_error("Failed to save inventory")

func load_inventory(filename: String = "inventory.json") -> Inventory:
	var path = SAVE_PATH + filename
	if not FileAccess.file_exists(path):
		return null
	
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		push_error("Failed to parse inventory save: %s" % json.get_error_message())
		return null
	
	var save_data = json.data
	
	var inventory = Inventory.new()
	inventory.max_slots = save_data.get("max_slots", 20)
	#inventory.max_weight = save_data.get("max_weight", 100.0)
	inventory._initialize_slots()
	
	var slots_data = save_data.get("slots", [])
	for i in mini(slots_data.size(), inventory.slots.size()):
		var slot_data = slots_data[i]
		if slot_data.get("empty", false):
			continue
		
		var item_id = StringName(slot_data.get("item_id", ""))
		var quantity = slot_data.get("quantity", 0)
		
		var item = ItemDB.get_item(item_id)
		if item:
			inventory.slots[i].item = item
			inventory.slots[i].quantity = quantity
		else:
			push_warning("Unknown item ID in save: %s" % item_id)
	
	#inventory.recalculate_weight()
	return inventory

func save_equipment(equipment: Equipment, filename: String = "equipment.json") -> void:
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("save"):
		dir.make_dir("save")
	
	var save_data = {"version": 1, "slots": {}}
	
	for slot_name in equipment.slot_definitions:
		var item = equipment.get_equipped(slot_name)
		if item:
			save_data.slots[str(slot_name)] = str(item.id)
		else:
			save_data.slots[str(slot_name)] = ""
	
	var json_string = JSON.stringify(save_data, "  ")
	var file = FileAccess.open(SAVE_PATH + filename, FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		file.close()

func load_equipment(equipment: Equipment, filename: String = "equipment.json") -> void:
	var path = SAVE_PATH + filename
	if not FileAccess.file_exists(path):
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	if json.parse(json_string) != OK:
		return
	
	var save_data = json.data
	var slots_data = save_data.get("slots", {})
	
	for slot_name_str in slots_data:
		var slot_name = StringName(slot_name_str)
		var item_id_str = slots_data[slot_name_str]
		if item_id_str != "":
			var item = ItemDB.get_item(StringName(item_id_str))
			if item:
				equipment.equip(slot_name, item)
