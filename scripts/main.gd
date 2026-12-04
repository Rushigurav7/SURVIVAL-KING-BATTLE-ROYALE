extends Node3D

const MOVE_SPEED := 8.0
const PLAYER_HP := 100
const STARTING_AMMO := 30
const MAX_AMMO := 30
const ENEMY_COUNT := 8
const FIRE_RANGE := 22.0
const FIRE_COOLDOWN := 0.28
const ENEMY_SPEED := 2.2
const ENEMY_DAMAGE := 8
const ENEMY_ATTACK_RANGE := 1.8
const ENEMY_ATTACK_DELAY := 1.0

var player: CharacterBody3D
var camera_pivot: Node3D
var health := PLAYER_HP
var ammo := STARTING_AMMO
var eliminations := 0
var enemies: Array[Node3D] = []
var move_vector := Vector2.ZERO
var hud_label: Label
var message_label: Label
var fire_timer := 0.0
var enemy_attack_timer := 0.0
var game_over := false
var reloading := false

func _ready() -> void:
	_build_world()
	_build_player()
	_build_enemies()
	_build_hud()
	_update_hud()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.66, 0.82)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.82, 0.9)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.4
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "ArenaGround"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	mesh.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.22, 0.38, 0.24)
	mesh.material_override = ground_mat
	ground.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(100, 0.2, 100)
	collision.shape = shape
	collision.position.y = -0.1
	ground.add_child(collision)
	add_child(ground)

	# Solid cover blocks so the arena has places to take cover.
	for i in range(12):
		var obstacle := StaticBody3D.new()
		var wall := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(2.5, 2.5, 2.5)
		wall.mesh = box
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.34, 0.36, 0.39)
		wall.material_override = mat
		obstacle.add_child(wall)
		var wall_collision := CollisionShape3D.new()
		var wall_shape := BoxShape3D.new()
		wall_shape.size = box.size
		wall_collision.shape = wall_shape
		obstacle.add_child(wall_collision)
		obstacle.position = Vector3(randf_range(-35, 35), 1.25, randf_range(-35, 35))
		add_child(obstacle)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1, 8)
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.45
	capsule.height = 1.8
	body_mesh.mesh = capsule
	var player_mat := StandardMaterial3D.new()
	player_mat.albedo_color = Color(0.12, 0.35, 0.9)
	body_mesh.material_override = player_mat
	player.add_child(body_mesh)
	var body_collision := CollisionShape3D.new()
	var body_shape := CapsuleShape3D.new()
	body_shape.radius = 0.45
	body_shape.height = 1.8
	body_collision.shape = body_shape
	player.add_child(body_collision)
	add_child(player)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 2.5, 0)
	player.add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 3.0, 7.0)
	camera.rotation_degrees.x = -15
	camera.current = true
	camera_pivot.add_child(camera)

func _build_enemies() -> void:
	for i in range(ENEMY_COUNT):
		var enemy := Node3D.new()
		enemy.name = "Enemy_%d" % (i + 1)
		enemy.position = Vector3(randf_range(-24, 24), 0.95, randf_range(-28, -10))
		var visual := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.48
		capsule.height = 1.9
		visual.mesh = capsule
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.16, 0.1)
		visual.material_override = mat
		enemy.add_child(visual)
		add_child(enemy)
		enemies.append(enemy)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 22)
	panel.add_child(hud_label)

	message_label = Label.new()
	message_label.anchor_left = 0.5
	message_label.anchor_top = 0.22
	message_label.anchor_right = 0.5
	message_label.anchor_bottom = 0.22
	message_label.offset_left = -220
	message_label.offset_right = 220
	message_label.add_theme_font_size_override("font_size", 32)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(message_label)

	var fire_button := Button.new()
	fire_button.text = "FIRE"
	fire_button.custom_minimum_size = Vector2(110, 70)
	fire_button.anchor_left = 1.0
	fire_button.anchor_top = 1.0
	fire_button.anchor_right = 1.0
	fire_button.anchor_bottom = 1.0
	fire_button.offset_left = -140
	fire_button.offset_top = -110
	fire_button.offset_right = -20
	fire_button.offset_bottom = -25
	layer.add_child(fire_button)
	fire_button.pressed.connect(_fire)

	var reload_button := Button.new()
	reload_button.text = "RELOAD"
	reload_button.custom_minimum_size = Vector2(100, 55)
	reload_button.anchor_left = 1.0
	reload_button.anchor_top = 1.0
	reload_button.anchor_right = 1.0
	reload_button.anchor_bottom = 1.0
	reload_button.offset_left = -255
	reload_button.offset_top = -95
	reload_button.offset_right = -150
	reload_button.offset_bottom = -35
	layer.add_child(reload_button)
	reload_button.pressed.connect(_reload)

	var up := _make_control_button(layer, "▲", Vector2(110, -180))
	var down := _make_control_button(layer, "▼", Vector2(110, -70))
	var left := _make_control_button(layer, "◀", Vector2(20, -125))
	var right := _make_control_button(layer, "▶", Vector2(200, -125))
	_bind_move_button(up, Vector2(0, -1))
	_bind_move_button(down, Vector2(0, 1))
	_bind_move_button(left, Vector2(-1, 0))
	_bind_move_button(right, Vector2(1, 0))

	var restart_button := Button.new()
	restart_button.text = "PLAY AGAIN"
	restart_button.anchor_left = 0.5
	restart_button.anchor_top = 0.5
	restart_button.anchor_right = 0.5
	restart_button.anchor_bottom = 0.5
	restart_button.offset_left = -85
	restart_button.offset_top = 55
	restart_button.offset_right = 85
	restart_button.offset_bottom = 110
	restart_button.visible = false
	layer.add_child(restart_button)
	restart_button.pressed.connect(_restart_game)
	set_meta("restart_button", restart_button)

func _make_control_button(layer: CanvasLayer, caption: String, offset: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(80, 65)
	button.anchor_left = 0.0
	button.anchor_top = 1.0
	button.anchor_right = 0.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + 80
	button.offset_bottom = offset.y + 65
	layer.add_child(button)
	return button

func _bind_move_button(button: Button, axis: Vector2) -> void:
	button.button_down.connect(func(): move_vector = axis)
	button.button_up.connect(func(): move_vector = Vector2.ZERO)

func _physics_process(delta: float) -> void:
	if player == null or game_over:
		return
	fire_timer = maxf(0.0, fire_timer - delta)
	var input_dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	if move_vector.length() > 0.1:
		input_dir = move_vector
	input_dir = input_dir.normalized()
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	player.velocity.x = direction.x * MOVE_SPEED
	player.velocity.z = direction.z * MOVE_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 20.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()

	if Input.is_action_just_pressed("ui_accept"):
		_fire()
	if Input.is_key_pressed(KEY_R):
		if not reloading and ammo < MAX_AMMO:
			_reload()
	_update_enemy_ai(delta)
	_update_hud()

func _update_enemy_ai(delta: float) -> void:
	if enemies.is_empty():
		return
	enemy_attack_timer = maxf(0.0, enemy_attack_timer - delta)
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var to_player := player.global_position - enemy.global_position
		to_player.y = 0.0
		var distance := to_player.length()
		if distance > ENEMY_ATTACK_RANGE:
			enemy.global_position += to_player.normalized() * ENEMY_SPEED * delta
			enemy.look_at(Vector3(player.global_position.x, enemy.global_position.y, player.global_position.z))
		elif enemy_attack_timer <= 0.0:
			health = maxi(0, health - ENEMY_DAMAGE)
			enemy_attack_timer = ENEMY_ATTACK_DELAY
			if health <= 0:
				_end_game(false)
				return

func _fire() -> void:
	if game_over or reloading or fire_timer > 0.0:
		return
	if ammo <= 0:
		message_label.text = "OUT OF AMMO - RELOAD!"
		return
	ammo -= 1
	fire_timer = FIRE_COOLDOWN
	var closest: Node3D = null
	var best_distance := FIRE_RANGE
	for enemy in enemies:
		if is_instance_valid(enemy):
			var distance := player.global_position.distance_to(enemy.global_position)
			if distance < best_distance:
				best_distance = distance
				closest = enemy
	if closest != null:
		enemies.erase(closest)
		closest.queue_free()
		eliminations += 1
		message_label.text = "ENEMY ELIMINATED!"
	else:
		message_label.text = "NO ENEMY IN RANGE"
	if enemies.is_empty():
		_end_game(true)
	_update_hud()

func _reload() -> void:
	if game_over or reloading or ammo == MAX_AMMO:
		return
	reloading = true
	message_label.text = "RELOADING..."
	await get_tree().create_timer(1.2).timeout
	if not game_over:
		ammo = MAX_AMMO
		reloading = false
		message_label.text = "READY!"
		_update_hud()

func _end_game(won: bool) -> void:
	game_over = true
	message_label.text = "YOU WIN!" if won else "GAME OVER"
	var restart_button := get_meta("restart_button") as Button
	restart_button.visible = true
	_update_hud()

func _restart_game() -> void:
	get_tree().reload_current_scene()

func _update_hud() -> void:
	if hud_label:
		hud_label.text = "SURVIVAL KING\nHP: %d   AMMO: %d/%d\nELIMS: %d   ENEMIES: %d" % [health, ammo, MAX_AMMO, eliminations, enemies.size()]
