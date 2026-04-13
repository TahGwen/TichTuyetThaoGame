extends Node2D

func _ready():
	if not get_node_or_null("/root/PauseManager"):
		var pm = CanvasLayer.new()
		pm.name = "PauseManager"
		pm.set_script(load("res://pause_manager.gd"))
		add_child(pm)

func _on_btn_quit_pressed() -> void:
	get_tree().quit()
	pass # Replace with function body.


func _on_btn_play_pressed() -> void:
	get_tree().change_scene_to_file("res://mode_scene.tscn")
	pass # Replace with function body.
