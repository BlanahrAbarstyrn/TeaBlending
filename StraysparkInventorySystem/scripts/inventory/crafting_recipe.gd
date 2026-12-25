class_name CraftingRecipe
extends Resource

@export var id: StringName = &""
@export var recipe_name: String = ""
@export var description: String = ""
@export var category: StringName = &"general"
@export var ingredients: Array[RecipeIngredient] = []
@export var results: Array[RecipeResult] = []
@export var crafting_time: float = 0.0 # seconds, 0 = instant
@export var required_station: StringName = &"" # Empty = craft anywhere
@export var required_level: int = 0


# recipe_ingredient.gd and recipe_result.gd are small Resources that hold
# an Item ID and quantity. They're entries inside the recipe's
# exported ingredients and results arrays.

# use the Item ID from any item in the database that can be used as
# an ingredient or be the result of a recipe to assign them to that 
# recipe

# the code will handle removing the ingredients from inventory and
# adding the result to inventory when crafting is complete
