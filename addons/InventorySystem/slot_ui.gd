class_name InventorySlotUI
extends Panel
## Visual UI cell for a single Inventory slot with drag-and-drop, shift-click split, and right-click take-one.

signal slot_clicked(slot_index: int, button_index: int)

const DEFAULT_SLOT_SIZE: Vector2 = Vector2(64.0, 64.0)

var inventory: Inventory = null
var slot_index: int = -1
var slot_number: int = 0
var selected: bool = false

var _icon_rect: TextureRect = null
var _count_label: Label = null
var _hotkey_label: Label = null
var _normal_style: StyleBoxFlat = null
var _selected_style: StyleBoxFlat = null
var _shift_click_armed: bool = false

func _init() -> void:
	custom_minimum_size = DEFAULT_SLOT_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_styles()
	_build_children()
	_apply_style()

func _build_styles() -> void:
	_normal_style = StyleBoxFlat.new()
	_normal_style.bg_color = Color(0.13, 0.15, 0.20, 0.95)
	_normal_style.border_color = Color(0.32, 0.36, 0.46, 1.0)
	_normal_style.set_border_width_all(2)
	_normal_style.set_corner_radius_all(6)
	
	_selected_style = StyleBoxFlat.new()
	_selected_style.bg_color = Color(0.20, 0.23, 0.32, 1.0)
	_selected_style.border_color = Color(0.96, 0.78, 0.24, 1.0)
	_selected_style.set_border_width_all(3)
	_selected_style.set_corner_radius_all(6)

func _build_children() -> void:
	_icon_rect = TextureRect.new()
	_icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon_rect.offset_left = 8.0
	_icon_rect.offset_top = 8.0
	_icon_rect.offset_right = -8.0
	_icon_rect.offset_bottom = -8.0
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_rect.visible = false
	add_child(_icon_rect)
	
	_hotkey_label = Label.new()
	_hotkey_label.position = Vector2(5.0, 2.0)
	_hotkey_label.size = Vector2(20.0, 16.0)
	_hotkey_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hotkey_label.add_theme_font_size_override("font_size", 11)
	_hotkey_label.add_theme_color_override("font_color", Color(0.70, 0.74, 0.82, 0.85))
	_hotkey_label.visible = false
	add_child(_hotkey_label)
	
	_count_label = Label.new()
	_count_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_count_label.offset_left = -36.0
	_count_label.offset_top = -22.0
	_count_label.offset_right = -5.0
	_count_label.offset_bottom = -2.0
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_label.add_theme_font_size_override("font_size", 14)
	_count_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	_count_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_count_label.add_theme_constant_override("outline_size", 3)
	_count_label.visible = false
	add_child(_count_label)

func _apply_style() -> void:
	add_theme_stylebox_override("panel", _selected_style if selected else _normal_style)

## Binds this UI slot to a backing Inventory and slot index.
func bind(inv: Inventory, index: int, hotkey_number: int = 0) -> void:
	inventory = inv
	slot_index = index
	slot_number = hotkey_number
	refresh()

## Sets whether this slot displays the active hotbar selection highlight.
func set_selected(is_selected: bool) -> void:
	if selected == is_selected:
		return
	selected = is_selected
	_apply_style()
	queue_redraw()

## Returns the text currently displayed in the stack count label (empty when count <= 1).
func get_count_text() -> String:
	return _count_label.text if _count_label.visible else ""

## Synchronizes visual elements (icon, count, tooltip, hotkey) with the bound inventory slot.
func refresh() -> void:
	if slot_number > 0:
		_hotkey_label.text = str(slot_number)
		_hotkey_label.visible = true
	else:
		_hotkey_label.text = ""
		_hotkey_label.visible = false
	
	var slot: Dictionary = {}
	if inventory != null and inventory.is_valid_index(slot_index):
		slot = inventory.get_slot(slot_index)
	
	if slot.is_empty():
		_icon_rect.texture = null
		_icon_rect.visible = false
		_count_label.text = ""
		_count_label.visible = false
		tooltip_text = ""
	else:
		var item: ItemData = slot["item"]
		var count: int = int(slot["count"])
		if item.icon != null:
			_icon_rect.texture = item.icon
			_icon_rect.visible = true
		else:
			_icon_rect.texture = null
			_icon_rect.visible = false
		
		if count > 1:
			_count_label.text = str(count)
			_count_label.visible = true
		else:
			_count_label.text = ""
			_count_label.visible = false
		
		tooltip_text = "%s (x%d)\n%s" % [item.display_name, count, item.description]
		
	queue_redraw()

func _draw() -> void:
	if inventory == null or not inventory.is_valid_index(slot_index):
		return
	var slot: Dictionary =  inventory.get_slot(slot_index)
	if slot.is_empty():
		return
	var item: ItemData = slot["item"]
	if item.icon != null:
		return
	
	# Draw a standalone placeholder icon (colored square + two-letter label) when icon is null.
	var margin: float = 10.0
	var inner_size: Vector2 = size - Vector2(margin * 2.0, margin * 2.0)
	if inner_size.x <= 4.0 or inner_size.y <= 4.0:
		inner_size = custom_minimum_size - Vector2(margin * 2.0, margin * 2.0)
	var rect: Rect2 = Rect2(Vector2(margin, margin), inner_size)
	draw_rect(rect, item.color, true)
	draw_rect(rect, item.color.lightened(0.28), false, 1.5)
	
	var font: Font = get_theme_default_font()
	if font != null:
		var label_text: String = item.get_short_label()
		var font_size: int = 18
		var text_size: Vector2 = font.get_string_size(
			label_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size
		)
		var baseline_pos: Vector2 = Vector2(
			rect.position.x + (rect.size.x - text_size.x) * 0.5,
			rect.position.y + (rect.size.y + font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
		)
		draw_string(
			font,
			baseline_pos + Vector2(1.0, 1.0),
			label_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size,
			Color(0.0, 0.0, 0.0, 0.75)
		)
		draw_string(
			font,
			baseline_pos,
			label_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size,
			Color(1.0, 1.0, 1.0, 1.0)
		)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		_shift_click_armed = false

func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event
	if mouse_event.button_index == MOUSE_BUTTON_LEFT:
		if mouse_event.pressed:
			slot_clicked.emit(slot_index, MOUSE_BUTTON_LEFT)
			_shift_click_armed = mouse_event.shift_pressed
		else:
			# Shift-click without dragging splits the stack into the first empty slot.
			if _shift_click_armed:
				_shift_click_armed = false
				if mouse_event.shift_pressed and inventory != null:
					inventory.split_stack(slot_index, -1)
					accept_event()
	elif mouse_event.button_index == MOUSE_BUTTON_RIGHT and mouse_event.pressed:
		_shift_click_armed = false
		slot_clicked.emit(slot_index, MOUSE_BUTTON_RIGHT)
		if inventory != null:
			inventory.take_one(slot_index, -1)
			accept_event()

## Builds a floating preview Control shown under the cursor while dragging.
func create_drag_preview(item: ItemData, preview_count: int) -> Control:
	var preview: Panel = Panel.new()
	preview.custom_minimum_size = Vector2(52.0, 52.0)
	preview.size = Vector2(52.0, 52.0)
	preview.mouse_filster = Control.MOUSE_FILTER_IGNORE
	
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.18, 0.25, 0.85)
	style.border_color = Color(0.85, 0.88, 0.95, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	preview.add_theme_stylebox_override("panel", style)
	
	if item.icon != null:
		var tex: TextureRect = TextureRect.new()
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.offset_left = 6.0
		tex.offset_top = 6.0
		tex.offset_right = -6.0
		tex.offset_bottom = -6.0
		tex.texture = item.icon
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(tex)
	else:
		var swatch: ColorRect = ColorRect.new()
		swatch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		swatch.offset_left = 7.0
		swatch.offset_top = 7.0
		swatch.offset_right = -7.0
		swatch.offset_bottom = -7.0
		swatch.color = item.color
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(swatch)
		
		var letters: Label = Label.new()
		letters.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		letters.text = item.get_short_label()
		letters.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letters.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
		letters.add_theme_font_size_override("font_size", 16)
		letters.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		preview.add_child(letters)
		
	if preview_count > 1:
		var badge: Label = Label.new()
		badge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		badge.offset_left = -30.0
		badge.offset_top = -20.0
		badge.offset_right = -4.0
		badge.offset_bottom = -2.0
		badge.text = str(preview_count)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_font_size_override("font_size", 13)
		badge.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		badge.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
		badge.add_theme_constant_override("outline_size", 2)
		preview.add_child(badge)

	return preview

func _get_drag_data(_at_position: Vector2) -> Variant:
	_shift_click_armed = false
	if inventory == null or not inventory.is_valid_index(slot_index):
		return null
	var slot: Dictionary = inventory.get_slot(slot_index)
	if slot.is_empty():
		return null
	
	var item: ItemData = slot["item"]
	var count: int = int(slot["count"])
	var is_split: bool = Input.is_key_pressed(KEY_SHIFT)
	var preview_count: int = ((count + 1) / 2) if (is_split and count > 1) else count
	
	# Guard set_drag_preview so direct unit tests outside an active viewport drag do not emit errors.
	if is_inside_tree() and get_viewport() != null and get_viewport().gui_is_dragging():
		set_drag_preview(create_drag_preview(item, preview_count))
	
	return {
		"source_inventory": inventory,
		"source_index": slot_index,
		"split": is_split,
	}

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not (data is Dictionary):
		return false
	var payload: Dictionary = data
	if not payload.has("source_inventory") or not payload.has("source_index") or not payload.has("split"):
		return false
	if not payload["source_inventory"] is Inventory:
		return false
	if not (payload["source_index"] is int):
		return false
	if not (payload["split"] is bool):
		return false
	if inventory == null or not inventory.is_valid_index(slot_index):
		return false
	
	var src_inv: Inventory = payload["source_inventory"]
	var src_idx: int = payload["source_index"]
	if not src_inv.is_valid_index(src_idx) or src_inv.is_slot_empty(src_idx):
		return false
	# Dropping on the same slot is a no-op.
	if src_inv == inventory and src_idx == slot_index:
		return false
	return true

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if not _can_drop_data(at_position, data):
		return
	var payload: Dictionary = data
	var src_inv: Inventory = payload["source_inventory"]
	var src_idx: int = payload["source_index"]
	var is_split: bool = payload["split"]
	
	if is_split:
		src_inv.split_stack_between(src_idx, inventory, slot_index)
	else:
		src_inv.move_slot_between(src_idx, inventory, slot_index)

## double check mouse_filter if drag and drop seems to do nothing
## various Control nodes have different default mouse settings
## which could swallow/stop the mouse click before it reaches the
## intended Control
## use MOUSE_FILTER_IGNORE on those nodes
