class_name Hotbar
extends HBoxContainer
## Hotbar bound to the first N slots of an Inventory, controlled by keys 1-9 and mouse wheel.

signal selection_changed(index: int, item: ItemData)

@export var slot_size: Vector2 = InventorySlotUI.DEFAULT_SLOT_SIZE

var _inventory: Inventory = null
var _slot_uis: Array[InventorySlotUI] = []
var _slot_count: int = 0
var _selected_index: int = -1


func _init() -> void:
	add_theme_constant_override("separation", 6)


## Binds the hotbar to the first count slots (default 9) of inv and builds its slot UIs.
func setup(inv: Inventory, count: int = 9) -> void:
	if _inventory != null and _inventory.changed.is_connected(refresh):
		_inventory.changed.disconnect(refresh)

	_inventory = inv
	_rebuild_slots(maxi(0, count))

	if _inventory != null:
		_inventory.changed.connect(refresh)

	if _slot_count > 0:
		_selected_index = -1
		select_slot(0)
	else:
		_selected_index = -1
	refresh()


func get_inventory() -> Inventory:
	return _inventory


func get_slot_count() -> int:
	return _slot_count


func get_selected_index() -> int:
	return _selected_index


func get_slot_ui(index: int) -> InventorySlotUI:
	if index < 0 or index >= _slot_uis.size():
		return null
	return _slot_uis[index]


## Returns a copy of the currently selected slot dictionary, or {} if empty/invalid.
func get_selected_slot() -> Dictionary:
	if _inventory == null or _selected_index < 0:
		return {}
	return _inventory.get_slot(_selected_index)


## Returns the ItemData in the currently selected hotbar slot, or null if empty.
func get_selected_item() -> ItemData:
	var slot: Dictionary = get_selected_slot()
	if slot.is_empty():
		return null
	return slot["item"] as ItemData


## Selects a hotbar slot with wrap-around when index is outside 0..slot_count - 1.
func select_slot(index: int) -> void:
	if _slot_count <= 0:
		return
	var wrapped: int = posmod(index, _slot_count)
	var changed_selection: bool = (wrapped != _selected_index)
	_selected_index = wrapped
	_update_highlights()
	if changed_selection:
		selection_changed.emit(_selected_index, get_selected_item())


func select_next() -> void:
	if _slot_count <= 0:
		return
	select_slot(_selected_index + 1)


func select_prev() -> void:
	if _slot_count <= 0:
		return
	select_slot(_selected_index - 1)


## Refreshes every hotbar slot UI and preserves the active highlight.
func refresh() -> void:
	for slot_ui: InventorySlotUI in _slot_uis:
		slot_ui.refresh()
	_update_highlights()


## Processes number keys 1-9 (top row and numpad) and mouse wheel scrolling.
## Returns true if the event changed or targeted hotbar selection.
func handle_input_event(event: InputEvent) -> bool:
	if _slot_count <= 0 or event == null:
		return false

	if event is InputEventKey:
		var key_event: InputEventKey = event
		if not key_event.pressed or key_event.echo:
			return false
		var target_index: int = _keycode_to_slot_index(key_event.keycode)
		if target_index >= 0 and target_index < _slot_count:
			select_slot(target_index)
			return true
		return false

	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if not mouse_event.pressed:
			return false
		if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			select_prev()
			return true
		if mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select_next()
			return true

	return false


func _unhandled_input(event: InputEvent) -> void:
	if handle_input_event(event):
		var vp: Viewport = get_viewport()
		if vp != null:
			vp.set_input_as_handled()


func _rebuild_slots(requested_count: int) -> void:
	for existing: InventorySlotUI in _slot_uis:
		if existing.get_parent() == self:
			remove_child(existing)
		existing.free()
	_slot_uis.clear()

	if _inventory == null:
		_slot_count = 0
		return

	_slot_count = mini(requested_count, _inventory.get_slot_count())
	for i: int in range(_slot_count):
		var slot_ui: InventorySlotUI = InventorySlotUI.new()
		slot_ui.custom_minimum_size = slot_size
		slot_ui.bind(_inventory, i, i + 1)
		slot_ui.slot_clicked.connect(_on_slot_clicked)
		add_child(slot_ui)
		_slot_uis.append(slot_ui)


func _on_slot_clicked(index: int, button_index: int) -> void:
	if button_index == MOUSE_BUTTON_LEFT and not Input.is_key_pressed(KEY_SHIFT):
		if index >= 0 and index < _slot_count:
			select_slot(index)


func _update_highlights() -> void:
	for i: int in range(_slot_uis.size()):
		_slot_uis[i].set_selected(i == _selected_index)


static func _keycode_to_slot_index(keycode: Key) -> int:
	if keycode >= KEY_1 and keycode <= KEY_9:
		return int(keycode - KEY_1)
	if keycode >= KEY_KP_1 and keycode <= KEY_KP_9:
		return int(keycode - KEY_KP_1)
	return -1
