class_name Inventory
extends RefCounted

## Fixed-size slot container holding empty slots ({}) or {item: ItemData, count: int).

signal changed
signal slot_changed(index: int)

var _slots: Array[Dictionary] = []

func _init(slot_count: int = 27) -> void:
	var safe_count: int = maxi(0, slot_count)
	_slots.resize(safe_count)
	for i: int in range(safe_count):
		_slots[i] = {}

func get_slot_count() -> int:
	return _slots.size()

func is_valid_index(index: int) -> bool:
	return index >= 0 and index < _slots.size()

func is_slot_empty(index: int) -> bool:
	if not is_valid_index(index):
		return true
	return _slots[index].is_empty()
 
## Returns a shallow copy of the slot dictionary, or {} if empty or out of bounds.
func get_slot(index: int) -> Dictionary:
	if not is_valid_index(index):
		return {}
	if _slots[index].is_empty():
		return {}
	return _slots[index].duplicate()

## Sets a slot directly, clamping count to item max_stack. Clears the slot if item is null or count <= 0.
func set_slot(index: int, item: ItemData, count: int) -> bool:
	if not is_valid_index(index):
		return false
	if item == null or count <= 0: 
		return clear_slot(index)
	var clamped: int = mini(count, item.get_effective_max_stack())
	_slots[index] = {
		"item": item,
		"count": clamped,
	}
	slot_changed.emit(index)
	changed.emit()
	return true

## Empties the slot at index. Returns false if index is out of bounds.
func clear_slot(index: int) -> bool:
	if not is_valid_index(index):
		return false
	var was_occupied: bool = not _slots[index].is_empty()
	_slots[index] = {}
	if was_occupied:
		slot_changed.emit(index)
		changed.emit()
	return true

## Empties every slot in the inventory.
func clear() -> void:
	var modified: Array[int] = []
	for i: int in range(_slots.size()):
		if not _slots[i].is_empty():
			_slots[i] = {}
			modified.append(i)
	if not modified.is_empty():
		for idx: int in modified:
			slot_changed.emit(idx)
		changed.emit()

## Returns the index of the first empty slot, or -1 when none are available
func find_first_empty_slot() -> int:
	for i: int in range(_slots.size()):
		if _slots[i].is_empty():
			return i
	return -1
