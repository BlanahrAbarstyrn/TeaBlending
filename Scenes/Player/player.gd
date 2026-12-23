class_name Player
extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var land_sound: AudioStreamPlayer = $LandSound
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var stand_collision: CollisionShape2D = $StandCollision
@onready var detect_platform: RayCast2D = $DetectPlatform

const GRAVITY: float = 690.0
const SPEED: float = 150.0
const JUMP_VELOCITY: float = -300.0
const MAX_FALL_VELOCITY: float = 400.0

var is_still: bool:
	get: return is_zero_approx(velocity.x)

var is_falling: bool:
	get: return velocity.y > 0.0

var is_ground: bool:
	get: return is_on_floor()

var _jumped: bool = false
var _crouched: bool = false
var _was_on_floor: bool = false
var _rolling: bool = false

func _input(event) -> void:
	if event.is_action_pressed("jump") and is_on_floor():
		_jumped = true
	if event.is_action_pressed("fall_through_platform"):
		if detect_platform.is_colliding() == true and _crouched == true:
			position.y += 5.0

func _ready() -> void:
	z_index = 0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	velocity.y += GRAVITY * delta
	# Clamp the rate of fall
	velocity.y = clampf(velocity.y, -10000.0, MAX_FALL_VELOCITY)
	if Input.is_action_pressed("crouch") and is_on_floor():
		_crouched = true
	if Input.is_action_just_released("crouch"):
		_crouched = false
		_rolling = false
	handle_movement()
	flip_sprite()
	move_and_slide()
	check_landed()
	check_for_z_adjust()

func flip_sprite() -> void:
	if !is_still:
		sprite_2d.flip_h = velocity.x < 0.0

func check_landed() -> void:
	if not _was_on_floor and is_on_floor():
		land_sound.play()
	_was_on_floor = is_on_floor()

func handle_movement() -> void:
	velocity.x = Input.get_axis("left", "right") * SPEED
	# if we are on floor and _jumped then jump!
	if is_on_floor() and _jumped:
		_jumped = false
		velocity.y = JUMP_VELOCITY
		jump_sound.play()
	if _crouched:
		if is_still:
			_rolling = false
		else:
			_rolling = true

func check_for_z_adjust() -> void:
	if !is_on_floor():
		z_index = 1
	else:
		z_index = 0
