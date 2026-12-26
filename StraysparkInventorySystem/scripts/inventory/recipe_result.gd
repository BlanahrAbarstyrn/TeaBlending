class_name RecipeResult
extends Resource

@export var item_id: StringName = &""
@export var quantity: int = 1
@export var chance: float = 1.0 # 1.0 = guaranteed, 0.5 = 50% chance

# used within crafting_recipe.gd - don't need to make
# resources directly from this script
