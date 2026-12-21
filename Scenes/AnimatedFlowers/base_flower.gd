class_name BaseFlower
extends Area2D

@onready var flower_10: AnimatedSprite2D = $"Flower-10"

var animation_frame: int = 4
var animation_speed: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	flower_10.frame = animation_frame
	flower_10.speed_scale = animation_speed


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
