#class_name ItemData
extends Resource

@export var id: StringName = &""
@export var name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var max_stack_size: int = 1
#@export var weight: float = 0.0
@export var value: int = 0
@export var item_type: ItemType = ItemType.MISC
@export var rarity: Rarity = Rarity.COMMON
@export var is_consumable: bool = false
@export var is_quest_item: bool = false

enum ItemType {
	WEAPON, # staffs - auto applied, spells and familiars added as weapons to be chosen
	ARMOR, # auto applied
	CONSUMABLE, # potions
	MATERIAL,
	QUEST,
	MISC,
	SOUL_JAR
}

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

func get_tooltip_text() -> String:
	var text := "[b]%s[/b]\n" % name
	text += "[color=gray]%s[/color]\n" % _get_rarity_string()
	text += description
	#if weight > 0:
		#text += "\n[color=yellow]Weight: %.1f[/color]" % weight
	if value > 0:
		text += "\n[color=gold]Value: %d[/color]" % value
	return text

func _get_rarity_string() -> String:
	match rarity:
		Rarity.COMMON: return "Common"
		Rarity.UNCOMMON: return "Uncommon"
		Rarity.RARE: return "Rare"
		Rarity.EPIC: return "Epic"
		Rarity.LEGENDARY: return "Legendary"
	return "Unknown"
