extends Node2D

@onready var player_hp_bar = $player/playerHP
@onready var enemy_hp_bar = $enemy/enemyHP
@onready var btn_fight = $Panel/Fight
@onready var btn_heavy = $Panel/Heavy
@onready var btn_block = $Panel/Block
@onready var btn_run = $Panel/Run
@onready var player_sprite = $player/player_pic/NemChua
@onready var enemy_sprite = $enemy/enemy_pic/SaneCombatRemove

var max_hp = 100
var player_hp = 100
var enemy_hp = 100

var player_action = ""
var enemy_action = ""

var current_turn_first = "player"
var turn_label: Label
var turn_arrow: Label
var arrow_tween: Tween

func _ready():
	randomize()
	
	# Đảm bảo PauseManager hoạt động kể cả khi Godot chưa Restart để nhận Autoload
	if not get_node_or_null("/root/PauseManager"):
		var pm = CanvasLayer.new()
		pm.name = "PauseManagerInjected"
		pm.set_script(load("res://pause_manager.gd"))
		add_child(pm)
		
	if player_hp_bar:
		player_hp_bar.max_value = max_hp
		player_hp_bar.value = player_hp
	if enemy_hp_bar:
		enemy_hp_bar.max_value = max_hp
		enemy_hp_bar.value = enemy_hp
	
	if btn_fight: btn_fight.pressed.connect(func(): _on_action_selected("attack"))
	if btn_heavy: btn_heavy.pressed.connect(func(): _on_action_selected("heavy_attack"))
	if btn_block: btn_block.pressed.connect(func(): _on_action_selected("block"))
	if btn_run: btn_run.pressed.connect(_on_run_pressed)
	
	# Khởi tạo Mũi tên chỉ người đi trước
	turn_arrow = Label.new()
	turn_arrow.text = "▼"
	var arrow_font = SystemFont.new()
	arrow_font.font_weight = 900
	turn_arrow.add_theme_font_size_override("font_size", 40)
	turn_arrow.add_theme_color_override("font_color", Color.WHITE)
	turn_arrow.add_theme_color_override("font_outline_color", Color.BLACK)
	turn_arrow.add_theme_constant_override("outline_size", 5)
	add_child(turn_arrow)
	
	# Gọi cập nhật vị trí lần đầu (chờ frame sau để lấy đúng tọa độ)
	call_deferred("update_turn_arrow")
	
func update_turn_arrow():
	if not player_sprite or not enemy_sprite: return
	
	if arrow_tween:
		arrow_tween.kill()
	var target_sprite = player_sprite if current_turn_first == "player" else enemy_sprite
	# Tọa độ chỉnh sửa cho nằm trên chính giữa đầu nhân vật (đã bù trừ width), đưa cao lên không chạm đầu
	var base_pos = target_sprite.global_position + Vector2(-15, -160)
	
	turn_arrow.global_position = base_pos
	
	arrow_tween = create_tween().set_loops()
	arrow_tween.tween_property(turn_arrow, "global_position:y", base_pos.y - 30, 0.5).set_trans(Tween.TRANS_SINE)
	arrow_tween.tween_property(turn_arrow, "global_position:y", base_pos.y, 0.5).set_trans(Tween.TRANS_SINE)

func _on_action_selected(action: String):
	player_action = action
	
	# AI Logic thông minh: Dựa vào lượt và máu
	var rand = randf()
	if current_turn_first == "enemy":
		# Địch đi trước: Nên tấn công vì có lợi thế không bị xé giáp
		if enemy_hp < 30 and rand < 0.3: enemy_action = "block"
		elif rand < 0.7: enemy_action = "attack"
		else: enemy_action = "heavy_attack"
	else:
		# Địch đi sau: Cảnh giác hơn. Hay bị lộ yếu điểm.
		if player_action == "attack": # Wait, player action is already selected, so AI shouldn't cheat.
			pass # Mặc dù biết player đã chọn gì nhưng AI chỉ nên "đoán"
			
		if enemy_hp <= 25: 
			# Gần chết, thủ thế kịch liệt 
			enemy_action = "block" if rand < 0.6 else "heavy_attack"
		else:
			# Có máu, chọn random nhưng nghiêng về Parry
			if rand < 0.4: enemy_action = "block"
			elif rand < 0.8: enemy_action = "attack"
			else: enemy_action = "heavy_attack"
	
	# Khóa UI trong khi diễn thực hiện (hành động animation chỉ diễn ra sau khi đã chọn)
	set_ui_disabled(true)
	
	# Bắt đầu vòng lặp xử lý kết quả
	resolve_turn()

func set_ui_disabled(disabled: bool):
	if btn_fight: btn_fight.disabled = disabled
	if btn_heavy: btn_heavy.disabled = disabled
	if btn_block: btn_block.disabled = disabled
	if btn_run: btn_run.disabled = disabled

func resolve_turn():
	await get_tree().create_timer(0.2).timeout
	
	# Lấy người đi trước từ biến xen kẽ
	var first = current_turn_first
	var second = "enemy" if first == "player" else "player"
	
	var first_action = player_action if first == "player" else enemy_action
	var second_action = enemy_action if first == "player" else player_action
	
	# 1. Người đi trước thực hiện hành động
	var dmg_dealt = await execute_action(first, first_action)
	
	if enemy_hp <= 0:
		game_over(true)
		return
	elif player_hp <= 0:
		game_over(false)
		return
		
	await get_tree().create_timer(0.3).timeout
		
	# 2. Người đi sau thực hiện (Chỉ khi người đi trước KHÔNG gây sát thương)
	if dmg_dealt:
		# Người đi trước đã gây sát thương thành công, người đi sau bị choáng (không làm gì)
		pass
	else:
		await execute_action(second, second_action)
		if enemy_hp <= 0:
			game_over(true)
			return
		elif player_hp <= 0:
			game_over(false)
			return
			
	# Chỉ định người đi trước cho lượt kế tiếp
	current_turn_first = second
	update_turn_arrow()
		
	# 3. Kết thúc lượt, mở khóa giao diện
	set_ui_disabled(false)

func execute_action(who: String, action: String):
	var attacker_sprite: Sprite2D
	var defender_sprite: Sprite2D
	var attacker_hp_bar: ProgressBar
	var target_hp_bar: ProgressBar
	var is_target_blocking = false
	
	if who == "player":
		attacker_sprite = player_sprite
		defender_sprite = enemy_sprite
		attacker_hp_bar = player_hp_bar
		target_hp_bar = enemy_hp_bar
		is_target_blocking = (enemy_action == "block")
	else:
		attacker_sprite = enemy_sprite
		defender_sprite = player_sprite
		attacker_hp_bar = enemy_hp_bar
		target_hp_bar = player_hp_bar
		is_target_blocking = (player_action == "block")

	if not attacker_sprite: return false

	if action == "attack":
		# Lắc nhẹ để tấn công
		var original_pos = attacker_sprite.position
		var tween = create_tween()
		for i in range(4):
			tween.tween_property(attacker_sprite, "position", original_pos + Vector2(randf_range(-15, 15), 0), 0.05)
		tween.tween_property(attacker_sprite, "position", original_pos, 0.05)
		await tween.finished
		
		# Tính sát thương
		var dmg = randi_range(5, 15)
		if who == "enemy": dmg = int(dmg * 1.25)
		
		if is_target_blocking:
			# Người bị đánh đang đỡ đòn => nháy sáng và né ST
			if defender_sprite:
				var def_tween = create_tween()
				def_tween.tween_property(defender_sprite, "modulate", Color(2, 2, 2), 0.1)
				def_tween.tween_property(defender_sprite, "modulate", Color(1, 1, 1), 0.1)
				await def_tween.finished
				
			# Perfect Parry: Kẻ đi sau phản sát thương kẻ chạy tới đánh
			if who == current_turn_first:
				var reflect_dmg = int(dmg * 0.5)
				if who == "player":
					player_hp = max(0, player_hp - reflect_dmg)
					if attacker_hp_bar: attacker_hp_bar.value = player_hp
				else:
					enemy_hp = max(0, enemy_hp - reflect_dmg)
					if attacker_hp_bar: attacker_hp_bar.value = enemy_hp
					
				# Chớp đỏ cho kẻ bị nảy sát thương
				var atk_tween = create_tween()
				atk_tween.tween_property(attacker_sprite, "modulate", Color(2, 0, 0), 0.1)
				atk_tween.tween_property(attacker_sprite, "modulate", Color(1, 1, 1), 0.1)
				await atk_tween.finished

			return false
		else:
			# Không đỡ đòn thì bị trừ máu ngẫu nhiên
			if who == "player":
				enemy_hp = max(0, enemy_hp - dmg)
				if target_hp_bar: target_hp_bar.value = enemy_hp
			else:
				player_hp = max(0, player_hp - dmg)
				if target_hp_bar: target_hp_bar.value = player_hp
				
			await get_tree().create_timer(0.2).timeout
			return true

	elif action == "heavy_attack":
		# Tụ lực lùi lại lấy đà
		var original_pos = attacker_sprite.position
		var move_dir = -30 if who == "player" else 30
		var tween = create_tween()
		tween.tween_property(attacker_sprite, "position:x", original_pos.x + move_dir, 0.3)
		# Vung tay húc thẳng bạo lực
		tween.tween_property(attacker_sprite, "position:x", original_pos.x - (move_dir * 2), 0.1)
		tween.tween_property(attacker_sprite, "position", original_pos, 0.2)
		await tween.finished
		
		# Siêu sát thương xé giáp
		var dmg = randi_range(15, 25)
		if who == "enemy": dmg = int(dmg * 1.25)
		
		if is_target_blocking:
			dmg = int(dmg * 1.5) # Vỡ giáp x1.5 sát thương
			if defender_sprite:
				var def_tween = create_tween()
				def_tween.tween_property(defender_sprite, "modulate", Color(5, 0, 0), 0.1)
				def_tween.tween_property(defender_sprite, "modulate", Color(1, 1, 1), 0.1)
				await def_tween.finished
				
		if who == "player":
			enemy_hp = max(0, enemy_hp - dmg)
			if target_hp_bar: target_hp_bar.value = enemy_hp
		else:
			player_hp = max(0, player_hp - dmg)
			if target_hp_bar: target_hp_bar.value = player_hp
			
		await get_tree().create_timer(0.2).timeout
		return true

	elif action == "block":
		# Hành động đỡ: Nhân vật sáng lên báo hiệu thủ thế
		var tween = create_tween()
		tween.tween_property(attacker_sprite, "modulate", Color(1.5, 1.5, 3), 0.2)
		tween.tween_property(attacker_sprite, "modulate", Color(1, 1, 1), 0.2)
		await tween.finished
		return false
		
	return false

func _on_run_pressed():
	game_over(false, "Thua Ngay Lập Tức\n(Bạn đã chọn Bảy Chọ)")

func game_over(win: bool, msg: String = ""):
	set_ui_disabled(true)
	var text = "CHIẾN THẮNG!" if win else "THẤT BẠI!"
	if msg != "":
		text = msg
		
	var label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 60)
	label.add_theme_color_override("font_color", Color.YELLOW if win else Color.RED)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 5)
	
	var sys_font = SystemFont.new()
	sys_font.font_weight = 700
	label.add_theme_font_override("font", sys_font)
	
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
	
	await get_tree().create_timer(2.0).timeout
	if win:
		get_tree().change_scene_to_file("res://victory.tscn")
	else:
		get_tree().change_scene_to_file("res://lose.tscn")
