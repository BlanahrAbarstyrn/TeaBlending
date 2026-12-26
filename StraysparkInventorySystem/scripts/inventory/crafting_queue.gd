class_name CraftingQueue
extends Node

signal craft_started(recipe: CraftingRecipe)
signal craft_progress(recipe: CraftingRecipe, progress: float)
signal craft_completed(recipe: CraftingRecipe)

var _current_recipe: CraftingRecipe = null
var _current_time: float = 0.0
var _is_crafting: bool = false
var _inventory: Inventory

func setup(inventory: Inventory) -> void:
	_inventory = inventory

func start_craft(recipe: CraftingRecipe, crafting_system: CraftingSystem, 
				station: StringName = &"") -> bool:
	if _is_crafting:
		return false
	
	var check = crafting_system.can_craft(recipe, _inventory, station)
	if not check.can_craft:
		return false
	
	# Remove ingredients immediately
	for ingredient in recipe.ingredients:
		_inventory.remove_item_by_id(ingredient.item_id, ingredient.quantity)
	
	_current_recipe = recipe
	_current_time = 0.0
	_is_crafting = true
	craft_started.emit(recipe)
	
	if recipe.crafting_time <= 0:
		_complete_craft()
	
	return true

func _process(delta: float) -> void:
	if not _is_crafting or _current_recipe == null:
		return
	
	_current_time += delta
	var progress = _current_time / _current_recipe.crafting_time
	craft_progress.emit(_current_recipe, clampf(progress, 0.0, 1.0))
	
	if _current_time >= _current_recipe.crafting_time:
		_complete_craft()

func _complete_craft() -> void:
	if _current_recipe == null:
		return
	
	for recipe_result in _current_recipe.results:
		if recipe_result.chance < 1.0 and randf() > recipe_result.chance:
			continue
		var item = ItemDB.get_item(recipe_result.item_id)
		if item:
			_inventory.add_item(item, recipe_result.quantity)
	
	craft_completed.emit(_current_recipe)
	_is_crafting = false
	_current_recipe = null
	_current_time = 0.0
