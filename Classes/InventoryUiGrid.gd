class_name InventoryUiGrid
extends Control

@export var data: InventoryData

@onready var item_description: Label = $"../../ColorRect/ItemDescription"

const INVENTORY_SLOT = preload("uid://c1qk6epcu1qwi")

func _ready() -> void:
	GameManager.inventory_shown.connect(update_inventory)
	GameManager.inventory_hidden.connect(clear_inventory)
	clear_inventory()

func clear_inventory() -> void:
	for item in get_children():
		item.queue_free()

func update_inventory() -> void:
	for s in data.slots:
		var new_slot = INVENTORY_SLOT.instantiate()
		add_child(new_slot)
		new_slot.slot_data = s
	
	get_child(0).grab_focus()

func update_item_description(description: String):
	item_description.text = description
