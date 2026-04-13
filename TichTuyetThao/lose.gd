extends Node2D

func _ready():
	var sys_font = SystemFont.new()
	sys_font.font_weight = 700
	
	var btn_retry = Button.new()
	btn_retry.text = "Thử lại"
	btn_retry.add_theme_font_size_override("font_size", 30)
	btn_retry.add_theme_font_override("font", sys_font)
	
	btn_retry.position = Vector2(1152/2.0 - 200, 648/2.0 + 20)
	btn_retry.size = Vector2(400, 60)
	btn_retry.pressed.connect(func(): get_tree().change_scene_to_file("res://combat.tscn"))
	add_child(btn_retry)
	
	var btn_main = Button.new()
	btn_main.text = "Quay lại màn hình chính"
	btn_main.add_theme_font_size_override("font_size", 30)
	btn_main.add_theme_font_override("font", sys_font)
	
	btn_main.position = Vector2(1152/2.0 - 200, 648/2.0 + 100)
	btn_main.size = Vector2(400, 60)
	btn_main.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
	add_child(btn_main)
