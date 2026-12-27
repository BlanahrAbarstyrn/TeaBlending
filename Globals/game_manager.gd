# GameManager
extends Node

#signal inventory_shown
#signal inventory_hidden

#@onready var inventory_ui_canvas: CanvasLayer = $InventoryUiCanvas

#var is_paused: bool = false
#
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("toggle_inventory"):
		#if is_paused == false:
			#show_inventory_screen()
		#else:
			#hide_inventory_screen()
#
#func show_inventory_screen() -> void:
	#get_tree().paused = true
	##inventory_ui_canvas.show()
	#is_paused = true
	##inventory_shown.emit()
#
#func hide_inventory_screen() -> void:
	#get_tree().paused = false
	##inventory_ui_canvas.hide()
	#is_paused = false
	##inventory_hidden.emit()
