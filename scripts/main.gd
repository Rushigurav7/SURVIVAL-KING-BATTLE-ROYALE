extends Node3D

const MOVE_SPEED := 8.0
const PLAYER_HP := 100

var player: CharacterBody3D
var camera_pivot: Node3D
var health := PLAYER_HP
var eliminations := 0
var targets: Array[Node3D] = []
var move_vector := Vector2.ZERO
var fire_requested := false
var hud_label: Label

func _ready() -> void:
	_build_world()
	_build_player()
	_build_targets()
	_build_hud()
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

	for i in range(12):
		var wall := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(2.5, 2.5, 2.5)
		wall.mesh = box
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.34, 0.36, 0.39)
		wall.material_override = mat
		wall.position = Vector3(randf_range(-35, 35), 1.25, randf_range(-35, 35))
		add_child(wall)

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

func _build_targets() -> void:
	for i in range(5):
		var target := Node3D.new()
		target.name = "TrainingTarget_%d" % i
		target.position = Vector3(-12 + i * 6, 1, -12)
		var visual := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.45
		capsule.height = 1.8
		visual.mesh = capsule
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.18, 0.12)
		visual.material_override = mat
		target.add_child(visual)
		add_child(target)
		targets.append(target)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 24)
	panel.add_child(hud_label)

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

	var up := _make_control_button(layer, "▲", Vector2(110, -180))
	var down := _make_control_button(layer, "▼", Vector2(110, -70))
	var left := _make_control_button(layer, "◀", Vector2(20, -125))
	var right := _make_control_button(layer, "▶", Vector2(200, -125))
	up.button_down.connect(func(): move_vector.y = -1)
	up.button_up.connect(func(): move_vector.y = 0 if move_vector.y < 0 else move_vector.y)
	down.button_down.connect(func(): move_vector.y = 1)
	down.button_up.connect(func(): move_vector.y = 0 if move_vector.y > 0 else move_vector.y)
	left.button_down.connect(func(): move_vector.x = -1)
	left.button_up.connect(func(): move_vector.x = 0 if move_vector.x < 0 else move_vector.x)
	right.button_down.connect(func(): move_vector.x = 1)
	right.button_up.connect(func(): move_vector.x = 0 if move_vector.x > 0 else move_vector.x)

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

func _physics_process(_delta: float) -> void:
	if player == null:
		return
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
		player.velocity.y -= 20.0 * _delta
	else:
		player.velocity.y = 0
	player.move_and_slide()
	if Input.is_action_just_pressed("ui_accept"):
		_fire()
	_update_hud()

func _fire() -> void:
	if targets.is_empty():
		return
	var closest: Node3D = null
	var best_distance := 18.0
	for target in targets:
		if is_instance_valid(target):
			var distance := player.global_position.distance_to(target.global_position)
			if distance < best_distance:
				best_distance = distance
				closest = target
	if closest != null:
		targets.erase(closest)
		closest.queue_free()
		eliminations += 1
	_update_hud()

func _update_hud() -> void:
	if hud_label:
		hud_label.text = "SURVIVAL KING\nHP: %d   ELIMS: %d\nTargets left: %d" % [health, eliminations, targets.size()]
