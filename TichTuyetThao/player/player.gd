extends CharacterBody2D

# Tốc độ di chuyển của nhân vật (pixel/giây)
@export var speed = 100.0 
# Kích thước của một ô trong game (bạn chỉnh số này bằng đúng kích thước sprite hoặc ô đất của bạn, ví dụ 16, 32, 64)
@export var tile_size = 16
 
@onready var anim = get_node("container/AnimatedSprite2D")
@onready var container = get_node("container")
var target_position = Vector2.ZERO
var is_moving = false

#func _ready():
	# Khi game bắt đầu, đặt mục tiêu là vị trí hiện tại và căn vào lưới (snap)
	#position = position.snapped(Vector2(tile_size, tile_size))
	#target_position = position

var auto_path: Array = []

func set_auto_path(new_path: Array):
	auto_path = new_path

func _physics_process(delta: float) -> void:
	if is_moving:
		move_to_target(delta)
	elif auto_path.size() > 0:
		var next_grid_pos = auto_path.pop_front()
		
		# Tính toán vị trí pixel từ lưới mê cung
		# Vì lưới vẽ theo kích thước tile_size và bắt đầu từ 0
		var next_target = Vector2(next_grid_pos.x * tile_size, next_grid_pos.y * tile_size)
		
		target_position = next_target
		is_moving = true
		
		# Lật sprite theo hướng di chuyển ngang
		if target_position.x < position.x:
			anim.flip_h = true
		elif target_position.x > position.x:
			anim.flip_h = false
	else:
		handle_input()

func handle_input():
	var direction = Vector2.ZERO
	
	# Chỉ cho phép di chuyển 4 hướng (không đi chéo)
	# Ưu tiên trục ngang hoặc dọc tùy vào phím nào ấn trước/sau, ở đây dùng logic if/elif để chặn đi chéo
	if Input.is_action_pressed("ui_right"):
		direction.x = 1
	elif Input.is_action_pressed("ui_left"):
		direction.x = -1
	elif Input.is_action_pressed("ui_down"):
		direction.y = 1
	elif Input.is_action_pressed("ui_up"):
		direction.y = -1

	# Nếu có phím bấm
	if direction != Vector2.ZERO:
		# Tính toán bước đi mong muốn
		var movement_vector = direction * tile_size
		
		# QUAN TRỌNG: Kiểm tra va chạm trước khi đi
		# test_move là hàm có sẵn của Godot, trả về true nếu hướng đó bị chặn
		if not test_move(transform, movement_vector):
			target_position = position + movement_vector
			is_moving = true
		# Nếu direction.x khác 0 (tức là đang nhấn A hoặc D)
		if direction.x != 0:
			# Thì mới gán scale.x theo hướng đó (1 hoặc -1)
	# Nếu đi sang trái (x < 0) thì flip_h = true
	# Nếu đi sang phải (x > 0) thì flip_h = false
			anim.flip_h = (direction.x < 0)
			
			# (Tùy chọn) Lật sprite theo hướng di chuyển
			# if direction.x != 0:
			# 	$Sprite2D.flip_h = direction.x < 0

func move_to_target(delta):
	# Hàm move_toward giúp di chuyển mượt mà từ vị trí A đến B
	position = position.move_toward(target_position, speed * delta)
	
	# Kiểm tra nếu đã đến đích
	if position == target_position:
		is_moving = false
	if is_moving:
		anim.play("move")
	else:
		anim.play("idle")
