extends Node2D

func _ready():
	if not get_node_or_null("/root/PauseManager"):
		var pm = CanvasLayer.new()
		pm.name = "PauseManager"
		pm.set_script(load("res://pause_manager.gd"))
		add_child(pm)

func _on_btn_p_layer_pressed() -> void:
	GameState.is_auto_play = false
	get_tree().change_scene_to_file("res://world.tscn")

func _on_btn_ai_pressed() -> void:
	GameState.is_auto_play = true
	get_tree().change_scene_to_file("res://world.tscn")

func _on_btn_p_layer_2_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")
