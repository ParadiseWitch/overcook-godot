extends CharacterBody2D

const WALK_SPEED = 500.0
const DASH_SPEED = 1200.0      # 冲刺速度
const DASH_DURATION = 0.1      # 冲刺持续时间
const DASH_CD = 0.4            # 冲刺冷却时间

var dash_timer = DASH_CD       # 冷却计时器
var is_dashing = false         # 是否正在冲刺
var dash_time = 0.0            # 冲刺已持续时间

func _physics_process(delta: float) -> void:
	# -------------------------
	# 获取移动方向
	# -------------------------
	var direction = Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		direction.x += 1
	elif Input.is_action_pressed("move_left"):
		direction.x -= 1
	if Input.is_action_pressed("move_down"):
		direction.y += 1
	elif Input.is_action_pressed("move_up"):
		direction.y -= 1
	direction = direction.normalized()
	
	# -------------------------
	# 设置朝向
	# -------------------------
	if direction != Vector2.ZERO:
		rotation = direction.angle()
	
	# -------------------------
	# 更新冲刺冷却计时器
	# -------------------------
	dash_timer += delta
	
	# -------------------------
	# 冲刺逻辑
	# -------------------------
	if Input.is_action_just_pressed("move_dash") and dash_timer >= DASH_CD:
		is_dashing = true
		dash_time = 0.0
		dash_timer = 0.0  # 重置冷却
	
	# 更新冲刺状态
	if is_dashing:
		dash_time += delta
		if dash_time >= DASH_DURATION:
			is_dashing = false
	
	# -------------------------
	# 设置移动速度
	# -------------------------
	var target_speed = DASH_SPEED if is_dashing else WALK_SPEED
	var current_speed = velocity.length()
	
	# 冲刺时快速加速,非冲刺时平滑过渡
	var accel_rate = 10000.0 if is_dashing else 3000.0
	var new_speed = move_toward(current_speed, target_speed, accel_rate * delta)
	
	# -------------------------
	# 移动角色
	# -------------------------
	if direction != Vector2.ZERO:
		velocity = direction * new_speed
	else:
		# 没有输入时减速（滑动一段距离）
		velocity = velocity.move_toward(Vector2.ZERO, 3000.0 * delta)

	move_and_slide()
