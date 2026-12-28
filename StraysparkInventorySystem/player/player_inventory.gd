#player_inventory.gd
extends Node

## Instantiate this node scene as a child of player

var inventory: Inventory
var equipment: Equipment
var inventory_ui: InventoryUI
var crafting_system: CraftingSystem

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Load or create inventory
	var save_system = get_node("/root/SaveSystem")
	inventory = save_system.load_inventory()
	if inventory == null:
		inventory = Inventory.new()
		inventory.max_slots = 24
		#inventory.max_weight = 150.0
		inventory._initialize_slots()
		_give_starter_items()

	#Setup equipment
	equipment = Equipment.new()
	save_system.load_equipment(equipment)
	
	# Connect equipment stat changes to player stats
	equipment.stats_changed.connect(_on_equipment_stats_changed)
	
	# Setup UI
	# Update this to match the project root autoload / game manager
	inventory_ui = get_node("/root/GameManager/InventoryUI")
	if not inventory_ui.is_node_ready():
		await inventory_ui.ready
	inventory_ui.setup(inventory)
	
	# Crafing system is an autoload
	crafting_system = get_node("/root/CraftingSystem")

func _give_starter_items() -> void:
	var first_chest_armor = ItemDB.get_item(&"Armor_001")
	var health_potion = ItemDB.get_item(&"Potion_001")
	var first_herb = ItemDB.get_item(&"LavenderHerb")
	var first_material = ItemDB.get_item(&"water_material")
	
	if first_chest_armor:
		inventory.add_item(first_chest_armor, 1)
	if health_potion:
		inventory.add_item(health_potion, 3)
	if first_herb:
		inventory.add_item(first_herb, 5)
	if first_material:
		inventory.add_item(first_material, 5)

func _on_equipment_stats_changed() -> void:
	var stats = equipment.get_total_stats()
	# Apply to player stats
	# ... your stat system here

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# Save on quit
		var save_system = get_node("/root/SaveSystem")
		save_system.save_inventory(inventory)
		save_system.save_equipment(equipment)
