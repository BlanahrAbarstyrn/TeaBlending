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

## Returns true when no empty slots remain in inventory.
func is_full() -> bool:
	return find_first_empty_slot() == -1

## Returns total quantity of items matching idd across all slots.
func count_item(id: StringName) -> int:
	if id == &"":
		return 0
	var total: int = 0
	for slot: Dictionary in _slots:
		if not slot.is_empty():
			var item: ItemData = slot["item"]
			if item.id == id:
				total += int(slot["count"])
	return total

## Adds newly picked-up item to inventory on existing stack first (up to count item)
## with remainder filling empty slots.
func add_item(item: ItemData, count: int = 1) -> int:
	if count <= 0:
		return 0
	if item == null:
		return count
	
	var remaining: int = count
	var limit: int = item.get_effective_max_stack()
	var modified: Array[int] = []
	
	# First pass: top off existing partial stacks of the same item.
	for i: int in range(_slots.size()):
		if remaining <= 0:
			break
		if _slots[i].is_empty():
			continue
		var slot_item: ItemData = _slots[i]["item"]
		if slot_item.id != item.id:
			continue
		var current: int = int(_slots[i]["count"])
		var space: int = limit - current
		if space <= 0:
			continue
		var to_add: int = mini(remaining, space)
		_slots[i]["count"] = current + to_add
		remaining -= to_add
		modified.append(i)
		
	# Second pass: place remaining items into empty slots
	for i: int in range(_slots.size()):
		if remaining <= 0:
			break
		if not _slots[i].is_empty():
			continue
		var to_place: int = mini(remaining, limit)
		_slots[i] = {
			"item": item,
			"count": to_place,
		}
		remaining -= to_place
		modified.append(i)
	
	if not modified.is_empty():
		for idx: int in modified:
			slot_changed.emit(idx)
		changed.emit()
	
	return remaining

## Removes up to count items matching id. Returns the number actually removed.
func remove_item(id: StringName, count: int = 1) -> int:
	if id == &"" or count <= 0:
		return 0
	
	var to_remove: int = count
	var removed: int = 0
	var modified: Array[int] = []
	
	for i: int in range(_slots.size()):
		if to_remove <= 0:
			break
		if _slots[i].is_empty():
			continue
		var slot_item: ItemData = _slots[i]["item"]
		if slot_item.id != id:
			continue
		var current: int = int(_slots[i]["count"])
		var take: int = mini(to_remove, current)
		var leftover: int = current - take
		if leftover <= 0:
			_slots[i] = {}
		else:
			_slots[i]["count"] = leftover
		to_remove -= take
		removed += take
		modified.append(i)
	
	if not modified.is_empty():
		for idx: int in modified:
			slot_changed.emit(idx)
			changed.emit()
	
	return removed

## Unconditionally swap the content of two distinct valid slots.
func swap(from_index: int, to_index: int) -> bool:
	if not is_valid_index(from_index) or not is_valid_index(to_index):
		return false
	if from_index == to_index:
		return false
	if _slots[from_index].is_empty() and _slots[to_index].is_empty():
		return false
	
	var tmp: Dictionary = _slots[from_index]
	_slots[from_index] = _slots[to_index]
	_slots[to_index] = tmp
	slot_changed.emit(from_index)
	slot_changed.emit(to_index)
	changed.emit()
	return true

## Moves a slot to another slot in the same inventory (moves, merges up to max stack, or swaps).
func move_slot(from_index: int, to_index: int) -> bool:
	return move_slot_between(from_index, self, to_index)

## Moves a slot from this inventory to target_inventory[to_index].
## Empty target moves the stack; matching item merges up to max_stack with overflow staying behind;
## different item swaps the two slots.
func move_slot_between(from_index: int, target_inventory: Inventory, to_index: int) -> bool:
	if target_inventory == null:
		return false
	if not is_valid_index(from_index) or not target_inventory.is_valid_index(to_index):
		return false
	if target_inventory == self and from_index == to_index:
		return false
	if _slots[from_index].is_empty():
		return false
	
	var src: Dictionary = _slots[from_index]
	var dst: Dictionary = target_inventory._slots[to_index]
	
	# Case 1: target slot is empty -> move entire stack.
	if dst.is_empty():
		target_inventory._slots[to_index] = src
		_slots[from_index] = {}
		_emit_pair_change(from_index, target_inventory, to_index)
		return true
	
	var src_item: ItemData = src["item"]
	var dst_item: ItemData = dst["item"]
	
	# Case 2: same item -> merge up to max stack, keeping overflow in source.
	if src_item.id == dst_item.id:
		var limit: int = dst_item.get_effective_max_stack()
		var dst_count: int = int(dst["count"])
		var space: int = limit - dst_count
		if space <= 0:
			return false
		var src_count: int = int(src["count"])
		var transfer: int = mini(src_count, space)
		dst["count"] = dst_count + transfer
		var remaining: int = src_count - transfer
		if remaining <= 0:
			_slots[from_index] = {}
		else:
			src["count"] = remaining
		_emit_pair_change(from_index, target_inventory, to_index)
		return true
	
	# Case 3: different items -> swap slots.
	_slots[from_index] = dst
	target_inventory._slots[to_index] = src
	_emit_pair_change(from_index, target_inventory, to_index)
	return true

## Splits half (rounded up) of from_index into to_index, or the first empty slot if to_index == -1.
func split_stack(from_index: int, to_index: int = -1) -> bool:
	return split_stack_between(from_index, self, to_index)

## Splits half (rounded up) of from_index into target_inventory[to_index] (or first empty slot if -1).
## Merges into an occupied slot only if it holds the same item with room below max_stack.
func split_stack_between(from_index: int, target_inventory: Inventory, to_index: int = -1) -> bool: 
	if target_inventory == null:
		return false
	if not is_valid_index(from_index) or _slots[from_index].is_empty():
		return false
	
	var src: Dictionary = _slots[from_index]
	var src_count: int = int(src["count"])
	# A stack of 1 cannot be split into two stacks.
	if src_count < 2: 
		return false
	
	var resolved_to: int = to_index
	if resolved_to == -1:
		resolved_to = target_inventory.find_first_empty_slot()
	if not target_inventory.is_valid_index(resolved_to):
		return false
	if target_inventory == self and from_index == resolved_to:
		return false
	
	var move_count: int = (src_count + 1) / 2
	return _transfer_partial(from_index, target_inventory, resolved_to, move_count)

## Moves 1 item from from_index into to_index (or the first empty slot if to_index == -1).
func take_one(from_index: int, to_index: int = -1) -> bool:
	return take_one_between(from_index, self, to_index)

## Moves 1 item from from_index into target_inventory[to_index] (or first empty slot if -1).
func take_one_between(from_index: int, target_inventory: Inventory, to_index: int = -1) -> bool:
	if target_inventory == null:
		return false
	if not is_valid_index(from_index) or _slots[from_index].is_empty():
		return false
		
	var src_count: int = int(_slots[from_index]["count"])
	var resolved_to: int = to_index
	if resolved_to == -1:
		# Do not bounce a single-item stack into another empty slot on auto-place.
		if src_count < 2:
			return false
		resolved_to = target_inventory.find_first_empty_slot()
	if not target_inventory.is_valid_index(resolved_to):
		return false
	if target_inventory == self and from_index == resolved_to:
		return false
	
	return _transfer_partial(from_index, target_inventory, resolved_to, 1)

func _transfer_partial(from_index: int, target_inventory: Inventory, to_index: int, amount: int) -> bool:
	if amount <= 0:
		return false
	var src: Dictionary = _slots[from_index]
	var src_item: ItemData = src["item"]
	var src_count: int = int(src["count"])
	var dst: Dictionary = target_inventory._slots[to_index]
	
	if dst.is_empty():
		var placed: int = mini(amount, mini(src_count, src_item.get_effective_max_stack()))
		if placed <= 0:
			return false
		target_inventory._slots[to_index] = {
			"item": src_item,
			"count": placed,
		}
		var leftover: int = src_count - placed
		if leftover <= 0:
			_slots[from_index] = {}
		else:
			src["count"] = leftover
		_emit_pair_change(from_index, target_inventory, to_index)
		return true
	
	var dst_item: ItemData = dst["item"]
	if dst_item.id != src_item.id:
		return false
	 
	var limit: int = dst_item.get_effective_max_stack()
	var dst_count: int = int(dst["count"])
	var space: int = limit - dst_count
	if space <= 0:
		return false
	
	var transfer: int = mini(mini(amount, src_count), space)
	if transfer <= 0:
		return false
	
	dst["count"] = dst_count + transfer
	var remaining: int = src_count - transfer
	if remaining <= 0:
		_slots[from_index] = {}
	else:
		src["count"] = remaining
	_emit_pair_change(from_index, target_inventory, to_index)
	return true

func _emit_pair_change(from_index: int, target_inventory: Inventory, to_index: int) -> void:
	slot_changed.emit(from_index)
	target_inventory.slot_changed.emit(to_index)
	changed.emit()
	if target_inventory != self:
		target_inventory.changed.emit()
