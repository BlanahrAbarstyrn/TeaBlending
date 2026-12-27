class_name InventorySlotUI
extends PanelContainer

signal slot_clicked(slot_index: int, button: MouseButton)
signal slot_drag_started(slot_index: int)

@onready var icon: TextureRect = $MarginContainer/Icon
@onready var quantity_label: Label = $QuantityLabel
@onready var highlight: ColorRect = $Highlight

var slot_index: int = -1
var _slot_data: InventorySlotData

func _ready() -> void:
	highlight.hide()

func setup(index: int, slot_data: InventorySlotData) -> void:
	slot_index = index
	_slot_data = slot_data
	refresh()

func refresh() -> void:
	if _slot_data == null or _slot_data.is_empty():
		icon.texture = null
		quantity_label.visible = false
		tooltip_text = ""
		return
	
	icon.texture = _slot_data.item.icon
	
	if _slot_data.quantity > 1:
		quantity_label.text = str(_slot_data.quantity)
		quantity_label.visible = true
	else:
		quantity_label.visible = false
	
	tooltip_text = _slot_data.item.get_tooltip_text()

func set_highlighted(enabled: bool) -> void:
	highlight.visible = enabled

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		slot_clicked.emit(slot_index, event.button_index)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if _slot_data == null or _slot_data.is_empty():
		return null
	
	slot_drag_started.emit(slot_index)
	
	# Create drag preview
	var preview = TextureRect.new()
	preview.texture = _slot_data.item.icon
	preview.custom_minimum_size = Vector2(48, 48)
	preview.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	set_drag_preview(preview)
	
	return {"slot_index": slot_index, "source": "inventory"}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("slot_index")

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is Dictionary and data.has("slot_index"):
		# Emit signal to let the parent handle the actual logic
		var from_index = data["slot_index"]
		var source = data.get("source", "inventory")
		# Parent connects to this and handles merge/swap
		slot_clicked.emit(slot_index, MOUSE_BUTTON_NONE)
