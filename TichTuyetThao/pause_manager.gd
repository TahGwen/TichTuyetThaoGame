extends CanvasLayer

var is_paused = false
var pause_panel: ColorRect
var btn_continue: Button
var btn_exit: Button
var btn_pause_ui: Button
var sys_font: SystemFont

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	
	sys_font = SystemFont.new()
	sys_font.font_weight = 700
	
	get_tree().node_added.connect(_on_node_added)
	
	# Can thiệp Sơn lại tất cả các nút bấm màn hình chính trực tiếp (bỏ qua idle frame)
	if get_tree().current_scene:
		_apply_style_to_existing_scene(get_tree().current_scene)
	_apply_style_to_existing_scene(get_tree().root)
	
	# Nút Tạm dừng ở góc phải trên
	btn_pause_ui = Button.new()
	btn_pause_ui.text = "|| Tạm Dừng"
	btn_pause_ui.add_theme_font_override("font", sys_font)
	btn_pause_ui.position = Vector2(1000, 20) # Vị trí góc trên bên phải
	btn_pause_ui.pressed.connect(toggle_pause)
	add_child(btn_pause_ui)
	
	# Khung mờ Pause bảo vệ mắt
	pause_panel = ColorRect.new()
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.color = Color(0, 0, 0, 0.7) # Dùng nền Color thay vì Modulate (cái mà làm đen lây sang cả nút bên trong)
	pause_panel.hide()
	add_child(pause_panel)
	
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)
	
	var title = Label.new()
	title.text = "ĐANG TẠM DỪNG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", sys_font)
	title.add_theme_font_size_override("font_size", 40)
	vbox.add_child(title)
	
	btn_continue = Button.new()
	btn_continue.text = "Tiếp Tục"
	btn_continue.add_theme_font_override("font", sys_font)
	btn_continue.add_theme_font_size_override("font_size", 24)
	btn_continue.pressed.connect(_on_continue_pressed)
	vbox.add_child(btn_continue)
	
	btn_exit = Button.new()
	btn_exit.text = "Lối Ra"
	btn_exit.add_theme_font_override("font", sys_font)
	btn_exit.add_theme_font_size_override("font_size", 24)
	btn_exit.pressed.connect(_on_exit_pressed)
	vbox.add_child(btn_exit)

func _process(_delta):
	# Chỉ hiển thị nút Tạm dừng ở màn hình World và Combat
	var current_scene_name = get_tree().current_scene.name if get_tree().current_scene else ""
	if current_scene_name == "World" or current_scene_name == "Combat":
		if not is_paused:
			btn_pause_ui.show()
		else:
			btn_pause_ui.hide()
	else:
		btn_pause_ui.hide()
		if is_paused: toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused
	pause_panel.visible = is_paused

func _on_continue_pressed():
	toggle_pause()

func _on_exit_pressed():
	toggle_pause()
	get_tree().change_scene_to_file("res://main.tscn")

func _on_node_added(node: Node):
	_apply_style_if_button(node)

func _apply_style_to_existing_scene(node: Node):
	_apply_style_if_button(node)
	for child in node.get_children():
		_apply_style_to_existing_scene(child)

func _apply_style_if_button(node: Node):
	if node is Button:
		node.add_theme_font_override("font", sys_font)
		node.add_theme_font_size_override("font_size", 24) # Chốt cỡ chữ tiêu chuẩn
		node.add_theme_color_override("font_color", Color(1, 1, 0.9)) # Trắng kem
		node.add_theme_color_override("font_outline_color", Color.BLACK)
		node.add_theme_constant_override("outline_size", 4)
		
		# Áp dụng Khung Ảnh cho nút
		var tex = load("res://PNG/asset/khung-removebg-preview.png")
		if tex:
			var normal_sb = StyleBoxTexture.new()
			normal_sb.texture = tex
			
			var hover_sb = StyleBoxTexture.new()
			hover_sb.texture = tex
			
			var pressed_sb = StyleBoxTexture.new()
			pressed_sb.texture = tex
			
			# Lên màu tùy chỉnh theo nút
			var base_color = Color(1, 1, 1) # Mặc định màu gốc của vân gỗ
			if node.name == "Fight":
				base_color = Color(0.8, 0.6, 0.2) # Vàng nâu
			elif node.name == "Heavy":
				base_color = Color(0.9, 0.2, 0.2) # Đỏ
			elif node.name == "Block":
				base_color = Color(0.6, 0.8, 1.0) # Trắng xanh dương
			elif node.name == "Run":
				base_color = Color(0.3, 0.8, 0.3) # Xanh lá
			
			normal_sb.modulate_color = base_color
			hover_sb.modulate_color = base_color.darkened(0.2) # Sẫm màu khi di chuột
			pressed_sb.modulate_color = base_color.darkened(0.5) # Rất sẫm khi bấm
			
			# Tinh chỉnh giãn mảng vân trong suốt (giữ khung ở lề ngoài)
			# Tăng lên 25-30 để 4 góc của khung (hoa văn viền) không bị móp méo khi kéo dãn
			var margin_size = 30
			normal_sb.texture_margin_left = margin_size
			normal_sb.texture_margin_right = margin_size
			normal_sb.texture_margin_top = margin_size
			normal_sb.texture_margin_bottom = margin_size
			hover_sb.texture_margin_left = margin_size
			hover_sb.texture_margin_right = margin_size
			hover_sb.texture_margin_top = margin_size
			hover_sb.texture_margin_bottom = margin_size
			pressed_sb.texture_margin_left = margin_size
			pressed_sb.texture_margin_right = margin_size
			pressed_sb.texture_margin_top = margin_size
			pressed_sb.texture_margin_bottom = margin_size
			
			node.add_theme_stylebox_override("normal", normal_sb)
			node.add_theme_stylebox_override("hover", hover_sb)
			node.add_theme_stylebox_override("pressed", pressed_sb)
			node.add_theme_stylebox_override("focus", normal_sb)
			
			# Canh lề chữ để chữ không bị tràn ra viền khung gỗ nếu khung dày
			node.add_theme_constant_override("h_separation", 0)
