extends Control
## Standalone playable demo scene combining a 27-slot Inventory, backpack grid, hotbar, and JSON save/load.

const TOTAL_SLOTS: int = 27
const HOTBAR_SLOTS: int = 9
const SAVE_PATH: String = "user://inventory_demo_save.json"

var inventory: Inventory = null
var inventory_ui: InventoryUI = null
var hotbar: Hotbar = null

var _selected_label: Label = null
var _status_label: Label = null


func _ready() -> void:
	inventory = Inventory.new(TOTAL_SLOTS)
	_build_ui()
	_populate_starter_items()
	_update_selected_label()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.09, 0.13, 1.0)
	add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 14)
	margin.add_child(root_vbox)

	var title: Label = Label.new()
	title.text = "Godot 4 Grid Inventory and Hotbar Demo"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98, 1.0))
	root_vbox.add_child(title)

	var help_label: Label = Label.new()
	help_label.text = "Drag: move / merge / swap  |  Shift+Drag: split half  |  Shift+Click: split to empty  |  Right-Click: take 1  |  1-9 / Wheel: hotbar"
	help_label.add_theme_font_size_override("font_size", 13)
	help_label.add_theme_color_override("font_color", Color(0.68, 0.73, 0.82, 1.0))
	root_vbox.add_child(help_label)

	# Action buttons bar.
	var controls_row: HBoxContainer = HBoxContainer.new()
	controls_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(controls_row)

	var add_random_btn: Button = Button.new()
	add_random_btn.text = "Add Random Item"
	add_random_btn.pressed.connect(_on_add_random_pressed)
	controls_row.add_child(add_random_btn)

	var starter_btn: Button = Button.new()
	starter_btn.text = "Reset Starter Items"
	starter_btn.pressed.connect(_on_reset_starter_pressed)
	controls_row.add_child(starter_btn)

	var clear_btn: Button = Button.new()
	clear_btn.text = "Clear"
	clear_btn.pressed.connect(_on_clear_pressed)
	controls_row.add_child(clear_btn)

	var save_btn: Button = Button.new()
	save_btn.text = "Save JSON"
	save_btn.pressed.connect(_on_save_pressed)
	controls_row.add_child(save_btn)

	var load_btn: Button = Button.new()
	load_btn.text = "Load JSON"
	load_btn.pressed.connect(_on_load_pressed)
	controls_row.add_child(load_btn)

	# Backpack section (slots 9..26).
	var backpack_header: Label = Label.new()
	backpack_header.text = "Backpack (Slots 10-27)"
	backpack_header.add_theme_font_size_override("font_size", 15)
	backpack_header.add_theme_color_override("font_color", Color(0.84, 0.88, 0.95, 1.0))
	root_vbox.add_child(backpack_header)

	var backpack_panel: PanelContainer = _make_frame_panel()
	root_vbox.add_child(backpack_panel)

	inventory_ui = InventoryUI.new()
	inventory_ui.set_inventory(inventory, HOTBAR_SLOTS, TOTAL_SLOTS - HOTBAR_SLOTS, 9)
	backpack_panel.add_child(inventory_ui)

	# Hotbar section (slots 0..8).
	var hotbar_header: Label = Label.new()
	hotbar_header.text = "Hotbar (Slots 1-9)"
	hotbar_header.add_theme_font_size_override("font_size", 15)
	hotbar_header.add_theme_color_override("font_color", Color(0.96, 0.82, 0.36, 1.0))
	root_vbox.add_child(hotbar_header)

	var hotbar_panel: PanelContainer = _make_frame_panel()
	root_vbox.add_child(hotbar_panel)

	hotbar = Hotbar.new()
	hotbar.setup(inventory, HOTBAR_SLOTS)
	hotbar.selection_changed.connect(_on_hotbar_selection_changed)
	hotbar_panel.add_child(hotbar)

	# Selection and status footer.
	_selected_label = Label.new()
	_selected_label.add_theme_font_size_override("font_size", 15)
	_selected_label.add_theme_color_override("font_color", Color(0.96, 0.86, 0.45, 1.0))
	root_vbox.add_child(_selected_label)

	_status_label = Label.new()
	_status_label.text = "Ready."
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color(0.65, 0.78, 0.68, 1.0))
	root_vbox.add_child(_status_label)

	inventory.changed.connect(_update_selected_label)


func _make_frame_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.12, 0.17, 1.0)
	style.border_color = Color(0.24, 0.28, 0.38, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _populate_starter_items() -> void:
	inventory.clear()
	inventory.add_item(ItemDB.get_item(&"sword"), 1)
	inventory.add_item(ItemDB.get_item(&"torch"), 12)
	inventory.add_item(ItemDB.get_item(&"apple"), 6)
	inventory.add_item(ItemDB.get_item(&"potion"), 3)
	inventory.set_slot(9, ItemDB.get_item(&"wood"), 40)
	inventory.set_slot(10, ItemDB.get_item(&"stone"), 28)


func _update_selected_label() -> void:
	if hotbar == null or _selected_label == null:
		return
	var idx: int = hotbar.get_selected_index()
	var slot: Dictionary = hotbar.get_selected_slot()
	if slot.is_empty():
		_selected_label.text = "Selected Hotbar Slot %d: (Empty)" % [idx + 1]
	else:
		var item: ItemData = slot["item"]
		_selected_label.text = "Selected Hotbar Slot %d: %s x%d - %s" % [
			idx + 1,
			item.display_name,
			int(slot["count"]),
			item.description,
		]


func _on_hotbar_selection_changed(_index: int, _item: ItemData) -> void:
	_update_selected_label()


func _on_add_random_pressed() -> void:
	var item: ItemData = ItemDB.get_random_item()
	if item == null:
		return
	var amount: int = 1 if item.max_stack == 1 else randi_range(1, mini(8, item.max_stack))
	var leftover: int = inventory.add_item(item, amount)
	var added: int = amount - leftover
	if leftover > 0:
		_status_label.text = "Added %d %s (%d did not fit; inventory full)." % [added, item.display_name, leftover]
	else:
		_status_label.text = "Added %d %s." % [added, item.display_name]


func _on_reset_starter_pressed() -> void:
	_populate_starter_items()
	_status_label.text = "Starter items restored."


func _on_clear_pressed() -> void:
	inventory.clear()
	_status_label.text = "Inventory cleared."


func _on_save_pressed() -> void:
	if InventorySave.save_to_file(inventory, SAVE_PATH):
		_status_label.text = "Saved inventory to %s." % SAVE_PATH
	else:
		_status_label.text = "Failed to save inventory."


func _on_load_pressed() -> void:
	if InventorySave.load_from_file(inventory, SAVE_PATH):
		_status_label.text = "Loaded inventory from %s." % SAVE_PATH
	else:
		_status_label.text = "No valid save file found at %s." % SAVE_PATH
