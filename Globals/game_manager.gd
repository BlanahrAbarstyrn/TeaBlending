# GameManager
extends Node

var is_paused: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		if is_paused == false:
			pause_game()
		else:
			unpause_game()

func pause_game() -> void:
	get_tree().paused = true
	is_paused = true


func unpause_game() -> void:
	get_tree().paused = false
	is_paused = false
