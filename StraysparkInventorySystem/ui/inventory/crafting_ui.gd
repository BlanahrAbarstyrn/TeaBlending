class_name CraftingUI
extends Control

@onready var recipe_list: ItemList = $PanelContainer/HSplitContainer/RecipeList
@onready var recipe_name_label: Label = $PanelContainer/HSplitContainer/Details/RecipeNameLabel
@onready var ingredients_container: VBoxContainer = $PanelContainer/HSplitContainer/Details/IngredientsContainer
@onready var results_container: VBoxContainer = $PanelContainer/HSplitContainer/Details/ResultsContainer
@onready var craft_button: Button = $PanelContainer/HSplitContainer/Details/CraftButton

var _crafting_system: CraftingSystem
var _inventory: Inventory
var _recipes: Array[CraftingRecipe] = []
var _selected_recipe: CraftingRecipe = null
var _current_station: StringName = &""

func _ready() -> void:
	hide()

func setup(crafting_system: CraftingSystem, inventory: Inventory, station: StringName = &"") -> void:
	_crafting_system = crafting_system
	_inventory = inventory
	_current_station = station
	
	_recipes = _crafting_system.get_recipes_for_station(station)
	_build_recipe_list()
	
	craft_button.pressed.connect(_on_craft_pressed)
	recipe_list.item_selected.connect(_on_recipe_selected)

func _build_recipe_list() -> void:
	recipe_list.clear()
	
	for recipe in _recipes:
		var can_craft = _crafting_system.can_craft(
			recipe, _inventory, _current_station
		)
		var display_name = recipe.recipe_name
		if not can_craft.can_craft:
			display_name += " (missing materials)"
		recipe_list.add_item(display_name)

func _on_recipe_selected(index: int) -> void:
	if index < 0 or index >= _recipes.size():
		return
	
	_selected_recipe = _recipes[index]
	_update_details()

func _update_details() -> void:
	if _selected_recipe == null:
		return
	
	recipe_name_label.text = _selected_recipe.recipe_name
	
	# Clear ingredients display
	for child in ingredients_container.get_children():
		child.queue_free()
	
	# Show ingredients
	for ingredient in _selected_recipe.ingredients:
		var item = ItemDB.get_item(ingredient.item_id)
		if item == null:
			continue
		
		var label = Label.new()
		var have = _inventory.count_item(ingredient.item_id)
		var need = ingredient.quantity
		#var color = "green" if have >= need else "red"
		var has_enough: bool = have >= need
		#label.text = "%s: [color=%s]%d/%d[/color]" % [item.name, color, have, need]
		label.text = "%s: %d/%d" % [item.name, have, need]
		#label.use_bbcode = false # Use RichTextLabel if you want colors
		label.add_theme_color_override("font_color", Color.GREEN if has_enough else Color.RED)
		label.text = "%s: %d/%d %s" % [item.name, have, need, "(OK)" if has_enough else "(need more)"]
	
	# Clear results display
	for child in results_container.get_children():
		child.queue_free()
	
	# Show results
	for recipe_result in _selected_recipe.results:
		var item = ItemDB.get_item(recipe_result.item_id)
		if item == null:
			continue
		
		var label = Label.new()
		var chance_text = ""
		if recipe_result.chance < 1.0:
			chance_text = " (%d%% chance)" % int(recipe_result.chance * 100)
		label.text = "%s x%d%s" % [item.name, recipe_result.quantity, chance_text]
		results_container.add_child(label)
	
	# Update craft button
	var can_craft = _crafting_system.can_craft(
		_selected_recipe, _inventory, _current_station
	)
	craft_button.disabled = not can_craft.can_craft
	craft_button.tooltip_text = can_craft.reason if not can_craft.can_craft else "Craft!"

func _on_craft_pressed() -> void:
	if _selected_recipe == null:
		return
	
	var success = _crafting_system.craft(
		_selected_recipe, _inventory, _current_station
	)
	
	if success:
		_build_recipe_list() # Refresh availability
		_update_details() # Refresh ingredient counts

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_crafting"):
		visible = not visible
