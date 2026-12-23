class_name BaseFlower
extends Area2D

signal harvested(collided_with: Area2D)

@export var animated_flower_scene: PackedScene
@export var particle_effects_scene: PackedScene
@export var growth_rate_per_phase: Array[float] = [120.0, 90.0, 60.0, 30.0]

@onready var frame_timer: Timer = $FrameTimer

var animation_frame: int = 4
var animation_speed: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	pass


func reset() -> void:
	animation_frame = 4
	animation_speed = 0.0
	particle_effects_scene.show()

func _on_area_entered(area: Area2D) -> void:
	harvested.emit(area)


func _on_frame_timer_timeout() -> void:
	pass # Replace with function body.
