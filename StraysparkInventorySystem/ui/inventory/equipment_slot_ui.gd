class_name EquipmentSlotUI
extends PanelContainer

@export var slot_type: StringName

@onready var icon: TextureRect = $HBoxContainer/Icon
@onready var slot_name_label: Label = $HBoxContainer/VBoxContainer/SlotNameLabel
@onready var item_name_label: Label = $HBoxContainer/VBoxContainer/ItemNameLabel
@onready var stat_label: Label = $HBoxContainer/VBoxContainer/StatLabel

var equipped_item: Resource

func set_equipped_item(item: Resource) -> void:
	equipped_item = item
	if item:
		icon.texture = item.icon
		item_name_label.text = item.name
		stat_label.text = item.description
	else:
		icon.texture = null
		item_name_label.text = "Empty"
		stat_label.text = ""

func _ready() -> void:
	slot_name_label.text = str(slot_type)
