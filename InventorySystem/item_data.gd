class_name ItemData
extends Resource
## Describes a stackable or unique item type stored in an Inventory

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export_range(1, 99) var max_stack: int = 1
@export var icon: Texture2D = null
@export var color: Color = Color(0.55, 0.55, 0.6, 1.0)

func _init(
	p_id: StringName = &"",
	p_display_name: String = "",
	p_description: String = "",
	p_max_stack: int = 1,
	p_color: Color = Color(0.55, 0.55, 0.6, 1.0),
	p_icon: Texture2D = null
) -> void:
		id = p_id
		display_name = p_display_name
		description = p_description
		max_stack = p_max_stack
		color = p_color
		icon = p_icon

## Ensures stack limit is positive after editing
func get_effective_max_stack() -> int:
	return maxi(1, max_stack)

## Returns placeholder initials for icon
func get_short_label() -> String:
	var source: String = display_name.strip_edges()
	if source.is_empty():
		source = String(id).strip_edges()
	if source.is_empty():
		return "??"
	var parts: PackedStringArray = source.split(" ", false)
	if parts.size() >= 2:
		return (parts[0].substr(0, 1) + parts[1].substr(0, 1)).to_upper()
	return source.substr(0, mini(2, source.length())).to_upper()
