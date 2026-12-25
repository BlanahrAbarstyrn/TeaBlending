class_name InventorySlotData
extends Resource

@export var item: ItemData = null
@export var quantity: int = 0

func is_empty() -> bool:
	return item == null or quantity <= 0

func can_stack_with(other_item: ItemData) -> bool:
	if is_empty():
		return true # empty slot accepts anything
	return item.id == other_item.id and quantity < item.max_stack_size

func available_stack_space() -> int:
	if is_empty():
		return 0 # doesn't make sense for empty slot
	return item.max_stack_size - quantity

func clear() -> void:
	item = null
	quantity = 0
