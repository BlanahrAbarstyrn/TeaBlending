# crafting_system.gd (Autoload)
extends Node

signal recipe_crafted(recipe: CraftingRecipe)
signal crafting_failed(recipe: CraftingRecipe, reason: String)

var _recipes: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_load_recipes("res://StraysparkInventorySystem/data/recipes/")

func _load_recipes(path: String) -> void:
	var dir = DirAccess.open(path)
	if dir == null:
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		var full_path = path.path_join(file_name)
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_recipes(full_path)
		elif file_name.ends_with(".tres") or file_name.ends_with(".res"):
			var resource = load(full_path)
			if resource is CraftingRecipe:
				_recipes[resource.id] = resource
		file_name = dir.get_next()
	
	dir.list_dir_end()

## Check if a recipe can be crafted with the given inventory.
func can_craft(recipe: CraftingRecipe, inventory: Inventory, 
				station: StringName = &"", player_level: int = 1) -> Dictionary:
	var result = {"can_craft": true, "reason": ""}
	
	# Check crafting station
	if recipe.required_station != &"" and recipe.required_station != station:
		result.can_craft = false
		result.reason = "Requires %s" % recipe.required_station
		return result
	
	# Check Level
	if player_level < recipe.required_level:
		result.can_craft = false
		result.reason = "Requires level %d" % recipe.required_level
		return result
	
	# Check ingredients
	for ingredient in recipe.ingredients:
		var count = ingredient.count_item(ingredient.item_id)
		if count < ingredient.quantity:
			result.can_craft = false
			var item_data = ItemDB.get_item(ingredient.item_id)
			var item_name = item_data.name if item_data else str(ingredient.item_id)
			result.reason = "Need %d %s (have %d)" % [
				ingredient.quantity, item_name, count
			] 
			return result
	
	# Check if results would fit in inventory
	# (Approximate -- doesn't account for freed ingredient slots)
	var empty_slots = 0
	for slot in inventory.slots:
		if slot.is_empty():
			empty_slots += 1
	
	var slots_needed = 0
	for recipe_result in recipe.results:
		if recipe_result.chance < 1.0:
			continue # Don't count uncertain results
		var item = ItemDB.get_item(recipe_result.item_id)
		if item:
			slots_needed += ceili(float(recipe_result.quantity) / item.max_stack_size)
	
	# Ingredients will free up slots, so subtract those
	var ingredient_slots_freed = recipe.ingredients.size() # rough estimate
	
	if slots_needed > empty_slots + ingredient_slots_freed:
		result.can_craft = false
		result.reason = "Not enough inventory space"
		return result
	
	return result

## Execute a craft. Returns true if successful.
func craft(recipe: CraftingRecipe, inventory: Inventory, station: StringName = &"", player_level: int = 1) -> bool:
	var check = can_craft(recipe, inventory, station, player_level)
	if not check.can_craft:
		crafting_failed.emit(recipe, check.reason)
		return false
	
	# Remove ingredients
	for ingredient in recipe.ingredients:
		var removed = inventory.remove_item_by_id(ingredient.item_id, ingredient.quantity)
		if removed < ingredient.quantity:
			# This shouldn't happen if can_craft passed, but safety check
			push_error("Failed to remove ingredient: %s" % ingredient.item_id)
			# TODO: Rollback logic here
			return false
	
	# Add results
	for recipe_result in recipe.results:
		# Check probability
		if recipe_result.chance < 1.0:
			if randf() > recipe_result.chance:
				continue # Didn't get this result
		
		var item = ItemDB.get_item(recipe_result.item_id)
		if item:
			var leftover = inventory.add_item(item, recipe_result.quantity)
			if leftover > 0:
				push_warning("Could not add all crafting results, %d lost" % leftover)
				# In a real game, drop overflow on the ground
		
	recipe_crafted.emit(recipe)
	return true

func get_recipes_for_station(station: StringName = &"") -> Array[CraftingRecipe]:
	var result: Array[CraftingRecipe] = []
	for recipe in _recipes.values():
		if recipe.required_station == station or recipe.required_station == &"":
			result.append(recipe)
	return result

func get_all_recipes() -> Array[CraftingRecipe]:
	var result: Array[CraftingRecipe] = []
	for recipe in _recipes.values():
		result.append(recipe)
	return result

func get_recipe(id: StringName) -> CraftingRecipe:
	return _recipes.get(id)
