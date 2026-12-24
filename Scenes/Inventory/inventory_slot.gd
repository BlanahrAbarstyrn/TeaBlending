class_name InventorySlot
extends Button

@onready var item_texture: TextureRect = $ItemTexture
@onready var qty_label: Label = $QtyLabel
@onready var inventory_ui_grid: InventoryUiGrid = $".."

var slot_data: InventorySlotData : set = set_slot_data

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	item_texture.texture = null
	qty_label.text = ""
	focus_entered.connect(item_focused)
	focus_exited.connect(description_clear)

func set_slot_data(value : InventorySlotData) -> void:
	slot_data = value
	if slot_data == null:
		return
	item_texture.texture = slot_data.item_data.texture
	qty_label.text = str(slot_data.quantity_collected)

func item_focused() -> void:
	if slot_data != null:
		if slot_data.item_data != null:
			inventory_ui_grid.update_item_description(slot_data.item_data.herb_description)

func description_clear() ->void:
	inventory_ui_grid.update_item_description("")
