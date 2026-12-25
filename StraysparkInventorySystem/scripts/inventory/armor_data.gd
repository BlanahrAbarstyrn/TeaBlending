class_name ArmorData
extends ItemData

@export var defense: float = 5.0
@export var armor_slot: ArmorSlot = ArmorSlot.SUIT
@export var resistance_physical: float = 0.0
@export var resistance_magical: float = 0.0

enum ArmorSlot { SUIT, } # full armor uprades - categories from example: HEAD, CHEST, LEGS, FEET, HANDS, SHIELD

func _init() -> void:
	item_type = ItemType.ARMOR
	max_stack_size = 1
