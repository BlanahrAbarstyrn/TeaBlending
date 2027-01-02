class_name InventoryUI
extends GridContainer
## Builds and updates a GridContainer of InventorySlotUI nodes backed by an Inventory.

@export var slot_size: Vector2 = InventorySlotUI.DEFAULT_SLOT_SIZE

var _inventory: Inventory = null
var _slot_uis: Array[InventorySlotUI] = []
var _start_index: int = 0
var _visible_count: int = -1

func _init() -> void:
	columns = 9
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 6)

## Connects this grid to an Inventory (or a slice of it) and builds the slot UI nodes.
func set_inventory(
	inv: Inventory,
	start_index: int = 0,
	visible_count: int = -1,
	col_count: int = 9
) -> void:
	if _inventory != null and _inventory.changed.is_connected(refresh):
		_inventory.changed.disconnect(refresh)
	
	_inventory = inv
	_start_index = maxi(0, start_index)
	_visible_count = visible_count
	columns = maxi(1, col_count)
	
	_rebuild_slots()
	
	if _inventory != null:
		_inventory.changed.connect(refresh)
	refresh()

func get_inventory() -> Inventory:
	return _inventory

func get_slot_ui_count() -> int:
	return _slot_uis.size()

func get_slot_ui(display_index: int) -> InventorySlotUI:
	if display_index < 0 or display_index >= _slot_uis.size():
		return null
	return _slot_uis[display_index]

## Refreshes every slot UI cell from the backing Inventory.
func refresh() -> void:
	for slot_ui: InventorySlotUI in _slot_uis:
		slot_ui.refresh()

func _rebuild_slots() -> void:
	for existing: InventorySlotUI in _slot_uis:
		if existing.get_parent() == self:
			remove_child(existing)
		existing.free()
	_slot_uis.clear()
	
	if _inventory == null:
		return
	
	var total_slots: int = _inventory.get_slot_count()
	if _start_index >= total_slots:
		return
	
	var count: int = total_slots - _start_index
	if _visible_count >= 0:
		count = mini(count, _visible_count)
	
	for offset: int in range(count):
		var inv_index: int = _start_index + offset
		var slot_ui: InventorySlotUI = InventorySlotUI.new()
		slot_ui.custom_minimum_size = slot_size
		slot_ui.bind(_inventory, inv_index, 0)
		add_child(slot_ui)
		_slot_uis.append(slot_ui)
