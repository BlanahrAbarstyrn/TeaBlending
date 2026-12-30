class_name InventoryUI
extends Control

@onready var grid: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/GridContainer
#@onready var weight_bar: ProgressBar = $PanelContainer/MarginContainer/VBoxContainer/WeightBar
#@onready var weight_label: Label = $PanelContainer/MarginContainer/VBoxContainer/WeightBar/Label

var _inventory: Inventory
var _slot_scene: PackedScene = preload("uid://ce2cy8xuxs1iq")
var _slot_uis: Array[InventorySlotUI] = []
var _drag_from_index: int = -1

func _ready() -> void:
	hide()

func setup(inventory: Inventory) -> void:
	_inventory = inventory
	
	# Connect signals
	_inventory.item_added.connect(_on_slot_updated)
	_inventory.item_removed.connect(_on_slot_updated)
	_inventory.item_changed.connect(_on_slot_updated)
	#_inventory.weight_changed.connect(_on_weight_changed)
	
	_build_grid()
	#_update_weight_display()

func _build_grid() -> void:
	# Clear existing
	#print("UI ready: ", is_node_ready())
	for child in grid.get_children():
		child.queue_free()
	_slot_uis.clear()
	
	# Clear slot UIs
	for i in _inventory.slots.size():
		var slot_ui: InventorySlotUI = _slot_scene.instantiate()
		grid.add_child(slot_ui)
		slot_ui.setup(i, _inventory.slots[i])
		slot_ui.slot_clicked.connect(_on_slot_clicked)
		slot_ui.slot_drag_started.connect(_on_drag_started)
		_slot_uis.append(slot_ui)

func _on_slot_updated(slot_index: int) -> void:
	if slot_index >= 0 and slot_index < _slot_uis.size():
		_slot_uis[slot_index].refresh()

#func _on_weight_changed(new_weight: float) -> void:
	#_update_weight_display()

#func _update_weight_display() -> void:
	#if _inventory == null:
		#return
	#weight_bar.value = _inventory.get_weight_ratio() * 100.0
	#weight_label.text = "%.1f / %.1f" % [_inventory.current_weight, _inventory.max_weight]

func _on_slot_clicked(slot_index: int, button: MouseButton) -> void:
	match button:
		MOUSE_BUTTON_LEFT:
			_handle_left_click(slot_index)
		MOUSE_BUTTON_RIGHT:
			_handle_right_click(slot_index)
		MOUSE_BUTTON_NONE:
			# Drag and drop
			if _drag_from_index >= 0:
				_handle_drop(slot_index)

func _on_drag_started(slot_index: int) -> void:
	_drag_from_index = slot_index

func _handle_left_click(slot_index: int) -> void:
	var slot = _inventory.slots[slot_index]
	if slot.is_empty():
		return
	
	# Could open context menu, use item, etc.
	if slot.item.is_consumable:
		_use_consumable(slot_index)

func _handle_right_click(slot_index: int) -> void:
	var slot = _inventory.slot[slot_index]
	if slot.is_empty():
		return
	
	if slot.quantity > 1:
		_inventory.split_stack(slot_index)

func _handle_drop(to_index: int) -> void:
	if _drag_from_index < 0:
		return
	
	_inventory.merge_slots(_drag_from_index, to_index)
	_drag_from_index = -1

func _use_consumable(slot_index: int) -> void:
	var slot = _inventory.slots[slot_index]
	if slot.is_empty() or not slot.item.is_consumable:
		return
	
	# Apply consumable effects (connect to your game systems)
	if slot.item is ConsumableData:
		var consumable = slot.item as ConsumableData
		# Emit a signal or call your player health system here
		print("Used %s: heal=%f mana=%f" % [
			consumable.name, consumable.heal_amount, consumable.mana_restore
		])
		
	_inventory.remove_item_at(slot_index, 1) # missed this line first time through guide?

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		visible = not visible
