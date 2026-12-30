class_name Equipment
extends Resource

## Equipment is a separate container from the main inventory.
## Each slot accepts only specific item types.

signal equipment_changed(slot_name: StringName)
signal stats_changed

# Equipment slots mapped by name
var _slots: Dictionary = {}

@export var slot_definitions: Array[StringName] = [
	&"head", &"chest", &"legs", &"feet", &"hands",
	&"weapon_main", &"weanpon_off", &"accessory_1", &"accessory_2"
]

func _init() -> void:
	for slot_name in slot_definitions:
		_slots[slot_name] = null

## Equip an item. Returns the previously equipped item (or null).
func equip(slot_name: StringName, item: ItemData) -> ItemData:
	if not _slots.has(slot_name):
		push_error("Invalid equipment slot: %s" % slot_name)
		return item # Return the item back, can't equip
	
	if not _can_equip_in_slot(slot_name, item):
		return item
	
	var previous = _slots[slot_name]
	_slots[slot_name] = item
	equipment_changed.emit(slot_name)
	stats_changed.emit()
	return previous

func unequip(slot_name: StringName) -> ItemData:
	if not _slots.has(slot_name):
		return null 
	
	var item = _slots[slot_name]
	_slots[slot_name] = null
	equipment_changed.emit(slot_name)
	stats_changed.emit()
	return item

func get_equipped(slot_name: StringName) -> ItemData:
	return _slots.get(slot_name)

func is_slot_empty(slot_name: StringName) -> bool:  # did I miss this first time through or is it newly added?
	return _slots.get(slot_name) == null

func _can_equip_in_slot(slot_name: StringName, item: ItemData) -> bool:
	if item == null:
		return true # Unequipping is always valid
	
	match slot_name:
		&"head":
			return item is ArmorData and item.armor_slot == ArmorData.ArmorSlot.HEAD
		&"chest":
			return item is ArmorData and item.armor_slot == ArmorData.ArmorSlot.CHEST
		&"legs":
			return item is ArmorData and item.armor_slot == ArmorData.ArmorSlot.LEGS
		&"feet":
			return item is ArmorData and item.armor_slot == ArmorData.ArmorSlot.FEET
		&"hands":
			return item is ArmorData and item.armor_slot == ArmorData.ArmorSlot.HANDS
		&"weapon_main":
			return item is WeaponData
		&"weapon_off":
			return item is ArmorData and item.armor_slot == ArmorData.ArmorSlot.SHIELD
		&"accessory_1", &"accessory_2":
			return item.item_type == ItemData.ItemType.MISC # Simplification
	return false

## Calculate total stat bonuses from all equipment - func newly added to guide 12/29
func get_total_stats() -> Dictionary:
	var stats = {
		"damage": 0.0,
		"defense": 0.0,
		"attack_speed": 0.0,
		"resistance_physical": 0.0,
		"resistence_magical": 0.0,
	}
	
	for slot_name in _slots:
		var item = _slots[slot_name]
		if item == null:
			continue
		
		if item is WeaponData:
			stats["damage"] += item.damage
			stats["attack_speed"] += item.attack_speed
		elif item is ArmorData:
			stats["defense"] += item.defense
			stats["resistance_physical"] += item.resistance_physical
			stats["resistence_magical"] += item.resistance_magical
	
	return stats

# Usage example -- equip from inventory
func equip_from_inventory(inventory: Inventory, slot_index: int, 
							equipment: Equipment, equip_slot: StringName) -> void:
	var inv_slot = inventory.slot[slot_index]
	if inv_slot.is_empty():
		return
	
	var item_to_equip = inv_slot.item
	var previous_item = equipment.equip(equip_slot, item_to_equip)
	
	# Remove equipped item from inventory
	inventory.remove_item_at(slot_index, 1)
	
	# Put previously equipped item back in inventory
	if previous_item != null:
		var leftover = inventory.add_item(previous_item, 1)
		if leftover > 0:
			# Inventory full, revert the equip
			equipment.equip(equip_slot, previous_item)
			inventory.add_item(item_to_equip, 1)
			push_warning("Inventory full, cannot swap equipment")
