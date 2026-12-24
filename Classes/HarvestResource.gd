class_name HarvestResource
extends Resource


@export var herb_name: String = "Default"
@export_multiline var herb_description: String = ""
@export_multiline var herb_effect: String = "i.e. Health, Stamina, Alertness, Memory, Focus"
@export var herb_rarity_factor: int = 1 # how easy is it to grow and collect
@export var recipe_quantity: int = 1 # how many recipes it's found in

@export var texture: Texture2D
