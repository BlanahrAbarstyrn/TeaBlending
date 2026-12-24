class_name ConsumableData
extends ItemData


@export var heal_amount: float = 0.0
@export var mana_restore: float = 0.0
@export var buff_effect: StringName = &""
@export var buff_duration: float = 0.0

func _init() -> void:
	item_type = ItemType.CONSUMABLE
	is_consumable = true
	max_stack_size = 99
