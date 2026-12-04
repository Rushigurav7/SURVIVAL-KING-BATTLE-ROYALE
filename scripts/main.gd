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

var network_address_input: LineEdit
var network_port_input: LineEdit
var network_status_label: Label
var remote_players: Dictionary = {}
var network_sync_timer := 0.0
const ONLINE_PORT := 2456
const ONLINE_MAX_CLIENTS := 50
var camera_pivot: Node3D
var player_camera: Camera3D
var scope_enabled := false
const NORMAL_CAMERA_FOV := 75.0
const SCOPE_CAMERA_FOV := 35.0
var health := PLAYER_HP
var armor := 50
var medkits := 2
var grenades := 2
var ammo := STARTING_AMMO
var reserve_ammo := 90
var weapon_magazines: Array[int] = [30, 6, 12]
var ammo_pickups: Array[Node3D] = []
var loot_items: Array[Node3D] = []
var loot_spawned := false
var helmet_durability := 0
var backpack_level := 0
var reserve_ammo_capacity := 180
var loot_button: Button
var speed_boost_timer := 0.0
var damage_boost_timer := 0.0
var shield_boost_timer := 0.0
var smoke_grenades := 1
var smoke_cloud_timer := 0.0
var weapon_damage_level := 0
var armor_repair_kits := 1
var extended_mag_level := 0
var smoke_button: Button
var armor_repair_button: Button
var eliminations := 0
var headshot_count := 0
var enemies: Array[Node3D] = []
var move_vector := Vector2.ZERO
var stamina := 100.0
var sprinting := false
var crouching := false
var sliding_timer := 0.0
var ping_marker: MeshInstance3D
var ping_timer := 0.0
var kill_feed: Label
var movement_button_layer: CanvasLayer
var match_elapsed := 0.0
var match_clock_label: Label
var minimap_label: Label
var combat_feedback_label: Label
var pause_button: Button
var match_paused := false
var kill_streak := 0
var last_kill_time := -99.0
var multi_kill_count := 0
var shots_fired := 0
var shots_hit := 0
var damage_dealt_total := 0
var hit_feedback_timer := 0.0
var zone_warning_label: Label
var player_xp := 0
var player_level := 1
var xp_to_next_level := 100
var match_reward_claimed := false
var headshot_bonus_diamonds := 0
var low_health_warning_label: Label
var ammo_warning_label: Label
var reload_status_label: Label
var damage_popup_label: Label
var achievement_label: Label
var achievement_unlocked := false
var total_survival_seconds := 0.0
var damage_received_total := 0
var ground_loot_collected := 0
var ammo_crates_collected := 0
var medkits_used_total := 0
var grenades_thrown_total := 0
var grenade_eliminations_total := 0
var distance_travelled := 0.0
var best_kill_streak := 0
var first_blood_claimed := false
var survival_mission_claimed := false
var hud_label: Label
var message_label: Label
var fire_timer := 0.0
var enemy_attack_timer := 0.0
var game_over := false
var reloading := false
var game_started := false
var character_catalog: Array = []
var selected_character: Dictionary = {}
var character_status_label: Label
var character_selector: PanelContainer
var ability_button: Button
var ability_active_timer := 0.0
var ability_cooldown_timer := 0.0
var selected_map: Dictionary = {"id": 1, "name": "Bermuda", "theme": "Tropical island", "ground": "#386b3b", "sky": "#6aa8d1"}
var ground_material: StandardMaterial3D
var world_environment: WorldEnvironment
var map_status_label: Label
var arena_obstacles: Array[Node3D] = []
var diamonds := 500
var training_mode := false
var emote_button: Button
var weapon_catalog: Array[Dictionary] = [
	{"name": "ASSAULT RIFLE", "damage": 35, "magazine": 30, "range": 22.0, "cooldown": 0.28},
	{"name": "SHOTGUN", "damage": 70, "magazine": 6, "range": 9.0, "cooldown": 0.8},
	{"name": "PISTOL", "damage": 25, "magazine": 12, "range": 15.0, "cooldown": 0.4}
]
var active_weapon_index := 0
var weapon_button: Button
var skin_button: Button
var vehicle_button: Button
var vehicle: Node3D
var in_vehicle := false
var vehicle_health := 100
var repair_kits := 1
var vehicle_collision_timer := 0.0
var safe_zone_visual: MeshInstance3D
var safe_zone_radius := 42.0
const SAFE_ZONE_START_RADIUS := 42.0
const SAFE_ZONE_MIN_RADIUS := 10.0
const SAFE_ZONE_SHRINK_SECONDS := 180.0
var safe_zone_elapsed := 0.0
var safe_zone_damage_timer := 0.0
var airdrop_elapsed := 0.0
var airdrop_spawned := false
var airdrop_collected := false
var airdrop_crate: Node3D
var teammate: Node3D
var player_downed := false
var teammate_revives := 1
var revive_timer := 0.0
var parachute_visual: Node3D
var parachute_deployed := false
var landing_in_progress := false
var plane_visual: Node3D
var plane_drop_pending := false
var plane_drop_elapsed := 0.0
var drop_location_index := 0
var drop_location_button: Button
var drop_locations: Array[Dictionary] = [
	{"name": "CENTRAL", "position": Vector3(0, 18, 8)},
	{"name": "EAST TOWN", "position": Vector3(18, 18, -14)},
	{"name": "WEST HILLS", "position": Vector3(-18, 18, 14)}
]
const PLANE_DROP_DELAY := 4.0
const PLANE_SPEED := 18.0
const PARACHUTE_DESCENT_SPEED := 4.0
const REVIVE_SECONDS := 5.0
var airdrop_button: Button
const AIRDROP_SPAWN_SECONDS := 60.0
var safe_zone_damage := 5
var repair_button: Button
var gun_visual: Node3D
var weapon_skin_index := 0
var weapon_skins: Array[Dictionary] = [
	{"name": "DEFAULT", "color": Color(0.16, 0.18, 0.2)},
	{"name": "GOLD", "color": Color(0.95, 0.66, 0.12)},
	{"name": "NEON", "color": Color(0.05, 0.85, 0.72)},
	{"name": "CRIMSON", "color": Color(0.78, 0.08, 0.12)}
]

func _ready() -> void:
	_load_wallet()
	_build_safe_zone()
	_build_world()
	_spawn_ammo_pickups()
	_build_teammate()
	_build_player()
	_build_enemies()
	_build_hud()
	_load_character_catalog()
	_build_character_selector()
	_update_hud()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	multiplayer.peer_connected.connect(_on_network_peer_connected)
	multiplayer.peer_disconnected.connect(_on_network_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_network_connected)
	multiplayer.connection_failed.connect(_on_network_connection_failed)
	multiplayer.server_disconnected.connect(_on_network_server_disconnected)
	if OS.get_cmdline_user_args().has("--server"):
		_start_dedicated_server()

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#6aa8d1")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.82, 0.9)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	world_environment = world_env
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
	ground_mat.albedo_color = Color("#386b3b")
	ground_material = ground_mat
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
		arena_obstacles.append(obstacle)

func _build_safe_zone() -> void:
	safe_zone_visual = MeshInstance3D.new()
	safe_zone_visual.name = "SafeZoneBoundary"
	var ring := TorusMesh.new()
	ring.inner_radius = 0.995
	ring.outer_radius = 1.0
	ring.ring_segments = 12
	ring.rings = 64
	safe_zone_visual.mesh = ring
	safe_zone_visual.position = Vector3(0, 0.12, 0)
	safe_zone_visual.rotation_degrees.x = 90.0
	safe_zone_visual.scale = Vector3(SAFE_ZONE_START_RADIUS, SAFE_ZONE_START_RADIUS, SAFE_ZONE_START_RADIUS)
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color(0.15, 0.85, 1.0, 0.8)
	ring_material.emission_enabled = true
	ring_material.emission = Color(0.05, 0.45, 0.8)
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	safe_zone_visual.material_override = ring_material
	add_child(safe_zone_visual)

func _update_safe_zone(delta: float) -> void:
	if training_mode or plane_drop_pending or landing_in_progress:
		return
	safe_zone_elapsed = minf(SAFE_ZONE_SHRINK_SECONDS, safe_zone_elapsed + delta)
	var shrink_progress := safe_zone_elapsed / SAFE_ZONE_SHRINK_SECONDS
	safe_zone_radius = lerpf(SAFE_ZONE_START_RADIUS, SAFE_ZONE_MIN_RADIUS, shrink_progress)
	if is_instance_valid(safe_zone_visual):
		safe_zone_visual.scale = Vector3(safe_zone_radius, safe_zone_radius, safe_zone_radius)
	var player_distance := Vector2(player.global_position.x, player.global_position.z).length()
	if player_distance > safe_zone_radius:
		safe_zone_damage_timer += delta
		if safe_zone_damage_timer >= 1.0:
			safe_zone_damage_timer = 0.0
			health = maxi(0, health - safe_zone_damage)
			message_label.text = "OUTSIDE SAFE ZONE! -%d HP" % safe_zone_damage
			if health <= 0:
				player_downed = true
				revive_timer = 0.0
				message_label.text = "YOU ARE DOWN! TEAMMATE IS RESCUING YOU"
	else:
		safe_zone_damage_timer = 0.0

func _spawn_airdrop() -> void:
	if airdrop_spawned or not game_started or training_mode:
		return
	airdrop_spawned = true
	airdrop_crate = Node3D.new()
	airdrop_crate.name = "SupplyAirdrop"
	var drop_angle := randf_range(0.0, TAU)
	var drop_distance := randf_range(8.0, maxf(9.0, safe_zone_radius * 0.65))
	airdrop_crate.position = Vector3(cos(drop_angle) * drop_distance, 0.0, sin(drop_angle) * drop_distance)
	var box := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(1.8, 1.2, 1.8)
	box.mesh = box_mesh
	box.position.y = 0.7
	var box_material := StandardMaterial3D.new()
	box_material.albedo_color = Color(0.75, 0.12, 0.08)
	box_material.metallic = 0.2
	box.material_override = box_material
	airdrop_crate.add_child(box)
	var lid := MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(1.9, 0.18, 1.9)
	lid.mesh = lid_mesh
	lid.position.y = 1.38
	var lid_material := StandardMaterial3D.new()
	lid_material.albedo_color = Color(0.95, 0.72, 0.18)
	lid.material_override = lid_material
	airdrop_crate.add_child(lid)
	var beacon := MeshInstance3D.new()
	var beacon_mesh := CylinderMesh.new()
	beacon_mesh.top_radius = 0.12
	beacon_mesh.bottom_radius = 0.12
	beacon_mesh.height = 7.0
	beacon.mesh = beacon_mesh
	beacon.position.y = 4.8
	var beacon_material := StandardMaterial3D.new()
	beacon_material.albedo_color = Color(1.0, 0.15, 0.08, 0.35)
	beacon_material.emission_enabled = true
	beacon_material.emission = Color(0.9, 0.05, 0.02)
	beacon_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = beacon_material
	airdrop_crate.add_child(beacon)
	add_child(airdrop_crate)
	message_label.text = "AIR DROP ARRIVED! FIND THE RED BEACON"
	_update_hud()

func _update_airdrop(delta: float) -> void:
	if training_mode or airdrop_collected or airdrop_spawned:
		return
	airdrop_elapsed += delta
	if airdrop_elapsed >= AIRDROP_SPAWN_SECONDS:
		_spawn_airdrop()

func _collect_airdrop() -> void:
	if not game_started or game_over:
		return
	if not is_instance_valid(airdrop_crate):
		message_label.text = "NO AIR DROP AVAILABLE"
		return
	if player.global_position.distance_to(airdrop_crate.global_position) > 3.5:
		message_label.text = "MOVE CLOSER TO THE AIR DROP"
		return
	reserve_ammo = mini(reserve_ammo_capacity, reserve_ammo + 60)
	grenades = mini(5, grenades + 1)
	medkits = mini(5, medkits + 1)
	airdrop_collected = true
	airdrop_crate.queue_free()
	message_label.text = "SUPPLY COLLECTED: +60 AMMO, +1 GRENADE, +1 MEDKIT"
	_update_hud()

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1, 8)
	_apply_character_look()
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
	player_camera = Camera3D.new()
	player_camera.position = Vector3(0, 3.0, 7.0)
	player_camera.rotation_degrees.x = -15
	player_camera.fov = NORMAL_CAMERA_FOV
	player_camera.current = true
	camera_pivot.add_child(player_camera)
	_build_gun_visual()
	_build_vehicle()

func _build_transport_plane() -> void:
	if is_instance_valid(plane_visual):
		plane_visual.queue_free()
	plane_visual = Node3D.new()
	plane_visual.name = "BattleDropPlane"
	var plane_material := StandardMaterial3D.new()
	plane_material.albedo_color = Color(0.58, 0.64, 0.7)
	plane_material.metallic = 0.35
	var fuselage := MeshInstance3D.new()
	var fuselage_mesh := BoxMesh.new()
	fuselage_mesh.size = Vector3(1.0, 1.0, 6.0)
	fuselage.mesh = fuselage_mesh
	fuselage.material_override = plane_material
	plane_visual.add_child(fuselage)
	var wings := MeshInstance3D.new()
	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(10.0, 0.22, 1.8)
	wings.mesh = wing_mesh
	wings.position.y = 0.05
	wings.material_override = plane_material
	plane_visual.add_child(wings)
	var tail := MeshInstance3D.new()
	var tail_mesh := BoxMesh.new()
	tail_mesh.size = Vector3(3.0, 0.18, 1.1)
	tail.mesh = tail_mesh
	tail.position = Vector3(0, 0.65, 2.3)
	tail.material_override = plane_material
	plane_visual.add_child(tail)
	var cockpit := MeshInstance3D.new()
	var cockpit_mesh := BoxMesh.new()
	cockpit_mesh.size = Vector3(0.65, 0.55, 1.1)
	cockpit.mesh = cockpit_mesh
	cockpit.position = Vector3(0, 0.55, -1.7)
	var glass_material := StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.12, 0.35, 0.48)
	glass_material.metallic = 0.6
	cockpit.material_override = glass_material
	plane_visual.add_child(cockpit)
	plane_visual.position = Vector3(-42, 26, 8)
	plane_visual.rotation.y = PI / 2.0
	add_child(plane_visual)

func _begin_plane_drop() -> void:
	_build_transport_plane()
	plane_drop_elapsed = 0.0
	plane_drop_pending = true
	if drop_location_button:
		drop_location_button.visible = true
		_update_drop_location_button()
	landing_in_progress = false
	parachute_deployed = false
	player.visible = false
	if is_instance_valid(teammate):
		teammate.visible = false
	message_label.text = "BOARD THE PLANE! DROP INCOMING"

func _update_plane_drop(delta: float) -> void:
	if not is_instance_valid(plane_visual):
		plane_drop_pending = false
		player.visible = true
		_deploy_parachute()
		return
	plane_drop_elapsed += delta
	plane_visual.position.x += PLANE_SPEED * delta
	if plane_drop_pending:
		player.global_position = plane_visual.global_position + Vector3(0, -2.0, 0)
		if plane_drop_elapsed >= PLANE_DROP_DELAY:
			plane_drop_pending = false
			player.global_position = drop_locations[drop_location_index]["position"]
			player.visible = true
			player.velocity = Vector3.ZERO
			if drop_location_button:
				drop_location_button.visible = false
			_deploy_parachute()
			message_label.text = "JUMP! PARACHUTE OPEN - LAND SAFELY"
	if plane_visual.position.x > 50.0:
		plane_visual.queue_free()

func _build_parachute() -> void:
	if is_instance_valid(parachute_visual):
		parachute_visual.queue_free()
	parachute_visual = Node3D.new()
	parachute_visual.name = "ParachuteCanopy"
	parachute_visual.position = Vector3(0, 3.1, 0)
	var canopy := MeshInstance3D.new()
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 1.0
	canopy_mesh.height = 0.8
	canopy.mesh = canopy_mesh
	canopy.scale = Vector3(2.8, 0.55, 2.8)
	var canopy_material := StandardMaterial3D.new()
	canopy_material.albedo_color = Color(0.95, 0.22, 0.12)
	canopy_material.roughness = 0.7
	canopy.material_override = canopy_material
	parachute_visual.add_child(canopy)
	for x in [-1.5, -0.5, 0.5, 1.5]:
		var line := MeshInstance3D.new()
		var line_mesh := CylinderMesh.new()
		line_mesh.top_radius = 0.018
		line_mesh.bottom_radius = 0.018
		line_mesh.height = 2.7
		line.mesh = line_mesh
		line.position = Vector3(x * 0.48, -1.35, 0)
		line.material_override = canopy_material
		parachute_visual.add_child(line)
	player.add_child(parachute_visual)
	parachute_visual.visible = false

func _deploy_parachute() -> void:
	parachute_deployed = true
	landing_in_progress = true
	_build_parachute()
	parachute_visual.visible = true
	if is_instance_valid(teammate):
		teammate.visible = false

func _finish_landing() -> void:
	landing_in_progress = false
	parachute_deployed = false
	if is_instance_valid(parachute_visual):
		parachute_visual.visible = false
	if is_instance_valid(teammate):
		teammate.visible = true
	message_label.text = "LANDED SAFELY! LOOT IS SCATTERED NEARBY"
	_spawn_ground_loot()
	_update_hud()

func _build_teammate() -> void:
	teammate = Node3D.new()
	teammate.name = "RescueTeammate"
	teammate.position = player.global_position + Vector3(2.0, 0.0, 2.0)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.7
	body.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.08, 0.55, 0.95)
	body.material_override = material
	teammate.add_child(body)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.18
	marker_mesh.height = 0.36
	marker.mesh = marker_mesh
	marker.position = Vector3(0, 1.15, 0)
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(0.2, 1.0, 0.55)
	marker_material.emission_enabled = true
	marker_material.emission = Color(0.05, 0.5, 0.15)
	marker.material_override = marker_material
	teammate.add_child(marker)
	add_child(teammate)

func _update_teammate(delta: float) -> void:
	if not is_instance_valid(teammate) or not is_instance_valid(player) or landing_in_progress or plane_drop_pending:
		return
	if not player_downed:
		var follow_position := player.global_position + Vector3(2.0, 0.0, 2.0)
		teammate.global_position = teammate.global_position.lerp(follow_position, minf(1.0, delta * 3.0))
		teammate.look_at(Vector3(player.global_position.x, teammate.global_position.y, player.global_position.z))
		return
	if teammate_revives <= 0:
		_end_game(false)
		return
	var teammate_distance := teammate.global_position.distance_to(player.global_position)
	if teammate_distance > 3.5:
		teammate.global_position = teammate.global_position.move_toward(player.global_position + Vector3(1.0, 0.0, 1.0), 4.0 * delta)
		message_label.text = "TEAMMATE COMING TO RESCUE..."
		return
	revive_timer += delta
	message_label.text = "BEING REVIVED... %.1f" % maxf(0.0, REVIVE_SECONDS - revive_timer)
	if revive_timer >= REVIVE_SECONDS:
		teammate_revives -= 1
		player_downed = false
		health = 50
		armor = maxi(0, armor)
		revive_timer = 0.0
		message_label.text = "TEAMMATE REVIVED YOU! +50 HP"
		_update_hud()

func _build_vehicle() -> void:
	vehicle = Node3D.new()
	vehicle.name = "DriveableJeep"
	vehicle.position = Vector3(-3.0, 0.0, 8.0)
	var chassis := MeshInstance3D.new()
	var chassis_mesh := BoxMesh.new()
	chassis_mesh.size = Vector3(2.2, 0.65, 3.4)
	chassis.mesh = chassis_mesh
	chassis.position.y = 0.65
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.12, 0.34, 0.22)
	body_material.metallic = 0.35
	chassis.material_override = body_material
	vehicle.add_child(chassis)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.75, 0.8, 1.7)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.32, -0.15)
	var cabin_material := StandardMaterial3D.new()
	cabin_material.albedo_color = Color(0.18, 0.25, 0.3)
	cabin.material_override = cabin_material
	vehicle.add_child(cabin)
	var wheel_mesh := CylinderMesh.new()
	wheel_mesh.top_radius = 0.38
	wheel_mesh.bottom_radius = 0.38
	wheel_mesh.height = 0.24
	for x in [-1.05, 1.05]:
		for z in [-1.05, 1.05]:
			var wheel := MeshInstance3D.new()
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, 0.38, z)
			var wheel_material := StandardMaterial3D.new()
			wheel_material.albedo_color = Color(0.06, 0.06, 0.06)
			wheel.material_override = wheel_material
			vehicle.add_child(wheel)
	add_child(vehicle)

func _check_vehicle_collision() -> void:
	if vehicle_collision_timer > 0.0 or vehicle_health <= 0:
		return
	for enemy in enemies.duplicate():
		if not is_instance_valid(enemy):
			continue
		if vehicle.global_position.distance_to(enemy.global_position) <= 2.4:
			vehicle_health = maxi(0, vehicle_health - 10)
			vehicle_collision_timer = 1.0
			var enemy_hp := int(enemy.get_meta("hp", 100))
			enemy_hp -= 50
			enemy.set_meta("hp", enemy_hp)
			if enemy_hp <= 0:
				enemies.erase(enemy)
				enemy.queue_free()
			message_label.text = "JEEP COLLISION! VEHICLE HP: %d" % vehicle_health
			if vehicle_health <= 0:
				in_vehicle = false
				vehicle_button.text = "VEHICLE DAMAGED"
				message_label.text = "JEEP BROKEN - REPAIR IT"
			_update_hud()
			return

func _repair_vehicle() -> void:
	if not game_started or game_over:
		return
	if vehicle_health >= 100:
		message_label.text = "JEEP DOES NOT NEED REPAIR"
		return
	if repair_kits <= 0:
		message_label.text = "NO REPAIR KIT AVAILABLE"
		return
	if player.global_position.distance_to(vehicle.global_position) > 4.0:
		message_label.text = "MOVE CLOSER TO THE JEEP TO REPAIR"
		return
	repair_kits -= 1
	vehicle_health = mini(100, vehicle_health + 50)
	if vehicle_health > 0:
		vehicle_button.text = "ENTER VEHICLE"
	message_label.text = "JEEP REPAIRED: +50 HP"
	_update_hud()


func _toggle_vehicle() -> void:
	if not game_started or game_over or not is_instance_valid(vehicle):
		return
	if not in_vehicle:
		if player.global_position.distance_to(vehicle.global_position) > 4.0:
			message_label.text = "MOVE CLOSER TO THE JEEP"
			return
		in_vehicle = true
		message_label.text = "VEHICLE ENTERED - DRIVE WITH DIRECTION BUTTONS"
		vehicle_button.text = "EXIT VEHICLE"
	else:
		in_vehicle = false
		player.global_position += Vector3(2.0, 0.0, 0.0)
		message_label.text = "VEHICLE EXITED"
		vehicle_button.text = "ENTER VEHICLE"
	_update_hud()


func _build_gun_visual() -> void:
	gun_visual = Node3D.new()
	gun_visual.name = "GunVisual"
	gun_visual.position = Vector3(0.48, 0.05, -0.38)
	player.add_child(gun_visual)
	var receiver := MeshInstance3D.new()
	var receiver_mesh := BoxMesh.new()
	receiver_mesh.size = Vector3(0.22, 0.18, 0.62)
	receiver.mesh = receiver_mesh
	receiver.name = "GunReceiver"
	gun_visual.add_child(receiver)
	var barrel := MeshInstance3D.new()
	var barrel_mesh := BoxMesh.new()
	barrel_mesh.size = Vector3(0.09, 0.09, 0.48)
	barrel.mesh = barrel_mesh
	barrel.position = Vector3(0, 0.02, -0.48)
	barrel.name = "GunBarrel"
	gun_visual.add_child(barrel)
	_apply_weapon_skin()

func _cycle_weapon_skin() -> void:
	if not game_started or game_over:
		return
	weapon_skin_index = (weapon_skin_index + 1) % weapon_skins.size()
	_apply_weapon_skin()
	message_label.text = "WEAPON SKIN: %s" % str(weapon_skins[weapon_skin_index].get("name", "DEFAULT"))
	_update_hud()

func _apply_weapon_skin() -> void:
	if gun_visual == null:
		return
	var skin: Dictionary = weapon_skins[weapon_skin_index]
	var skin_color: Color = skin.get("color", Color(0.16, 0.18, 0.2))
	for part in gun_visual.get_children():
		if part is MeshInstance3D:
			var material := StandardMaterial3D.new()
			material.albedo_color = skin_color
			material.metallic = 0.72
			material.roughness = 0.3
			part.material_override = material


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
		enemy.set_meta("hp", 100)
		add_child(enemy)
		enemies.append(enemy)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	drop_location_button = Button.new()
	drop_location_button.text = "DROP: CENTRAL"
	drop_location_button.custom_minimum_size = Vector2(190, 54)
	drop_location_button.anchor_left = 1.0
	drop_location_button.anchor_right = 1.0
	drop_location_button.offset_left = -215
	drop_location_button.offset_right = -20
	drop_location_button.offset_top = 24
	drop_location_button.offset_bottom = 78
	drop_location_button.visible = false
	layer.add_child(drop_location_button)
	drop_location_button.pressed.connect(_cycle_drop_location)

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


	match_clock_label = Label.new()
	match_clock_label.position = Vector2(18, 155)
	match_clock_label.add_theme_font_size_override("font_size", 22)
	layer.add_child(match_clock_label)
	minimap_label = Label.new()
	minimap_label.position = Vector2(0.72 * get_viewport().get_visible_rect().size.x, 105)
	minimap_label.custom_minimum_size = Vector2(190, 130)
	minimap_label.add_theme_font_size_override("font_size", 18)
	minimap_label.text = "MINIMAP\n+----------------+\n|  ENEMIES       |\n|      P         |\n|                |\n+----------------+"
	layer.add_child(minimap_label)
	combat_feedback_label = Label.new()
	combat_feedback_label.anchor_left = 0.5
	combat_feedback_label.anchor_right = 0.5
	combat_feedback_label.anchor_top = 0.42
	combat_feedback_label.anchor_bottom = 0.42
	combat_feedback_label.offset_left = -150
	combat_feedback_label.offset_right = 150
	combat_feedback_label.add_theme_font_size_override("font_size", 30)
	combat_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(combat_feedback_label)
	zone_warning_label = Label.new()
	zone_warning_label.anchor_left = 0.5
	zone_warning_label.anchor_right = 0.5
	zone_warning_label.anchor_top = 0.12
	zone_warning_label.anchor_bottom = 0.12
	zone_warning_label.offset_left = -180
	zone_warning_label.offset_right = 180
	zone_warning_label.add_theme_font_size_override("font_size", 24)
	zone_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(zone_warning_label)
	pause_button = Button.new()
	pause_button.text = "PAUSE"
	pause_button.position = Vector2(18, 215)
	pause_button.custom_minimum_size = Vector2(110, 48)
	layer.add_child(pause_button)
	pause_button.pressed.connect(_toggle_pause)


	low_health_warning_label = Label.new()
	low_health_warning_label.position = Vector2(18, 250)
	low_health_warning_label.add_theme_font_size_override("font_size", 22)
	layer.add_child(low_health_warning_label)
	ammo_warning_label = Label.new()
	ammo_warning_label.position = Vector2(18, 280)
	ammo_warning_label.add_theme_font_size_override("font_size", 20)
	layer.add_child(ammo_warning_label)
	reload_status_label = Label.new()
	reload_status_label.position = Vector2(18, 310)
	reload_status_label.add_theme_font_size_override("font_size", 20)
	layer.add_child(reload_status_label)
	damage_popup_label = Label.new()
	damage_popup_label.anchor_left = 0.5
	damage_popup_label.anchor_right = 0.5
	damage_popup_label.anchor_top = 0.34
	damage_popup_label.anchor_bottom = 0.34
	damage_popup_label.offset_left = -100
	damage_popup_label.offset_right = 100
	damage_popup_label.add_theme_font_size_override("font_size", 28)
	damage_popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(damage_popup_label)
	achievement_label = Label.new()
	achievement_label.anchor_left = 0.5
	achievement_label.anchor_right = 0.5
	achievement_label.anchor_top = 0.2
	achievement_label.anchor_bottom = 0.2
	achievement_label.offset_left = -200
	achievement_label.offset_right = 200
	achievement_label.add_theme_font_size_override("font_size", 25)
	achievement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(achievement_label)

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

	weapon_button = Button.new()
	weapon_button.text = "WEAPON"
	weapon_button.custom_minimum_size = Vector2(110, 52)
	weapon_button.anchor_left = 1.0
	weapon_button.anchor_top = 1.0
	weapon_button.anchor_right = 1.0
	weapon_button.anchor_bottom = 1.0
	weapon_button.offset_left = -390
	weapon_button.offset_top = -245
	weapon_button.offset_right = -275
	weapon_button.offset_bottom = -190
	layer.add_child(weapon_button)
	weapon_button.pressed.connect(_switch_weapon)

	var medkit_button := Button.new()
	medkit_button.text = "MEDKIT"
	medkit_button.custom_minimum_size = Vector2(105, 52)
	medkit_button.anchor_left = 1.0
	medkit_button.anchor_top = 1.0
	medkit_button.anchor_right = 1.0
	medkit_button.anchor_bottom = 1.0
	medkit_button.offset_left = -520
	medkit_button.offset_top = -110
	medkit_button.offset_right = -410
	medkit_button.offset_bottom = -55
	layer.add_child(medkit_button)
	medkit_button.pressed.connect(_use_medkit)

	var grenade_button := Button.new()
	grenade_button.text = "GRENADE"
	grenade_button.custom_minimum_size = Vector2(105, 52)
	grenade_button.anchor_left = 1.0
	grenade_button.anchor_top = 1.0
	grenade_button.anchor_right = 1.0
	grenade_button.anchor_bottom = 1.0
	grenade_button.offset_left = -520
	grenade_button.offset_top = -175
	grenade_button.offset_right = -410
	grenade_button.offset_bottom = -120
	layer.add_child(grenade_button)
	grenade_button.pressed.connect(_throw_grenade)

	var ammo_button := Button.new()
	ammo_button.text = "PICK AMMO"
	ammo_button.custom_minimum_size = Vector2(105, 52)
	ammo_button.anchor_left = 1.0
	ammo_button.anchor_top = 1.0
	ammo_button.anchor_right = 1.0
	ammo_button.anchor_bottom = 1.0
	ammo_button.offset_left = -520
	ammo_button.offset_top = -245
	ammo_button.offset_right = -410
	ammo_button.offset_bottom = -190
	layer.add_child(ammo_button)
	ammo_button.pressed.connect(_pickup_ammo)

	var scope_button := Button.new()
	scope_button.text = "SCOPE x1"
	scope_button.custom_minimum_size = Vector2(105, 52)
	scope_button.anchor_left = 1.0
	scope_button.anchor_top = 1.0
	scope_button.anchor_right = 1.0
	scope_button.anchor_bottom = 1.0
	scope_button.offset_left = -390
	scope_button.offset_top = -175
	scope_button.offset_right = -275
	scope_button.offset_bottom = -120
	layer.add_child(scope_button)
	scope_button.pressed.connect(_toggle_scope)

	skin_button = Button.new()
	skin_button.text = "SKIN"
	skin_button.custom_minimum_size = Vector2(100, 52)
	skin_button.anchor_left = 1.0
	skin_button.anchor_top = 1.0
	skin_button.anchor_right = 1.0
	skin_button.anchor_bottom = 1.0
	skin_button.offset_left = -255
	skin_button.offset_top = -175
	skin_button.offset_right = -150
	skin_button.offset_bottom = -120
	layer.add_child(skin_button)
	skin_button.pressed.connect(_cycle_weapon_skin)

	vehicle_button = Button.new()
	vehicle_button.text = "ENTER VEHICLE"
	vehicle_button.custom_minimum_size = Vector2(130, 52)
	vehicle_button.anchor_left = 0.0
	vehicle_button.anchor_top = 1.0
	vehicle_button.anchor_right = 0.0
	vehicle_button.anchor_bottom = 1.0
	vehicle_button.offset_left = 18
	vehicle_button.offset_top = -250
	vehicle_button.offset_right = 150
	vehicle_button.offset_bottom = -195
	layer.add_child(vehicle_button)
	vehicle_button.pressed.connect(_toggle_vehicle)

	repair_button = Button.new()
	repair_button.text = "REPAIR JEEP"
	repair_button.custom_minimum_size = Vector2(120, 52)
	repair_button.anchor_left = 0.0
	repair_button.anchor_top = 1.0
	repair_button.anchor_right = 0.0
	repair_button.anchor_bottom = 1.0
	repair_button.offset_left = 18
	repair_button.offset_top = -310
	repair_button.offset_right = 145
	repair_button.offset_bottom = -255
	layer.add_child(repair_button)
	repair_button.pressed.connect(_repair_vehicle)

	airdrop_button = Button.new()
	airdrop_button.text = "LOOT AIRDROP"
	airdrop_button.custom_minimum_size = Vector2(125, 52)
	airdrop_button.anchor_left = 0.0
	airdrop_button.anchor_top = 1.0
	airdrop_button.anchor_right = 0.0
	airdrop_button.anchor_bottom = 1.0
	airdrop_button.offset_left = 18
	airdrop_button.offset_top = -375
	airdrop_button.offset_right = 150
	airdrop_button.offset_bottom = -320
	layer.add_child(airdrop_button)
	airdrop_button.pressed.connect(_collect_airdrop)

	loot_button = Button.new()
	loot_button.text = "PICK LOOT"
	loot_button.custom_minimum_size = Vector2(125, 52)
	loot_button.anchor_left = 0.0
	loot_button.anchor_top = 1.0
	loot_button.anchor_right = 0.0
	loot_button.anchor_bottom = 1.0
	loot_button.offset_left = 18
	loot_button.offset_top = -440
	loot_button.offset_right = 150
	loot_button.offset_bottom = -385
	layer.add_child(loot_button)
	loot_button.pressed.connect(_pickup_ground_loot)

	smoke_button = Button.new()
	smoke_button.text = "SMOKE"
	smoke_button.custom_minimum_size = Vector2(105, 50)
	smoke_button.anchor_left = 0.0
	smoke_button.anchor_top = 1.0
	smoke_button.anchor_right = 0.0
	smoke_button.anchor_bottom = 1.0
	smoke_button.offset_left = 160
	smoke_button.offset_top = -440
	smoke_button.offset_right = 270
	smoke_button.offset_bottom = -385
	layer.add_child(smoke_button)
	smoke_button.pressed.connect(_use_smoke_grenade)

	armor_repair_button = Button.new()
	armor_repair_button.text = "REPAIR ARMOR"
	armor_repair_button.custom_minimum_size = Vector2(130, 50)
	armor_repair_button.anchor_left = 0.0
	armor_repair_button.anchor_top = 1.0
	armor_repair_button.anchor_right = 0.0
	armor_repair_button.anchor_bottom = 1.0
	armor_repair_button.offset_left = 160
	armor_repair_button.offset_top = -380
	armor_repair_button.offset_right = 295
	armor_repair_button.offset_bottom = -325
	layer.add_child(armor_repair_button)
	armor_repair_button.pressed.connect(_repair_armor)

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

	var sprint_button := _make_control_button(layer, "SPRINT", Vector2(300, -125))
	sprint_button.custom_minimum_size = Vector2(100, 55)
	sprint_button.offset_right = 400
	sprint_button.offset_bottom = -70
	sprint_button.button_down.connect(func(): sprinting = true)
	sprint_button.button_up.connect(func(): sprinting = false)
	var jump_button := _make_control_button(layer, "JUMP", Vector2(300, -195))
	jump_button.custom_minimum_size = Vector2(100, 55)
	jump_button.offset_right = 400
	jump_button.offset_bottom = -140
	jump_button.pressed.connect(_jump_player)
	var crouch_button := _make_control_button(layer, "CROUCH", Vector2(410, -125))
	crouch_button.custom_minimum_size = Vector2(100, 55)
	crouch_button.offset_right = 510
	crouch_button.offset_bottom = -70
	crouch_button.pressed.connect(_toggle_crouch)
	var slide_button := _make_control_button(layer, "SLIDE", Vector2(410, -195))
	slide_button.custom_minimum_size = Vector2(100, 55)
	slide_button.offset_right = 510
	slide_button.offset_bottom = -140
	slide_button.pressed.connect(_slide_player)
	var melee_button := _make_control_button(layer, "MELEE", Vector2(520, -125))
	melee_button.custom_minimum_size = Vector2(100, 55)
	melee_button.offset_right = 620
	melee_button.offset_bottom = -70
	melee_button.pressed.connect(_melee_attack)
	var ping_button := _make_control_button(layer, "PING", Vector2(520, -195))
	ping_button.custom_minimum_size = Vector2(100, 55)
	ping_button.offset_right = 620
	ping_button.offset_bottom = -140
	ping_button.pressed.connect(_place_ping)
	kill_feed = Label.new()
	kill_feed.position = Vector2(18, 180)
	kill_feed.add_theme_font_size_override("font_size", 18)
	layer.add_child(kill_feed)

	ability_button = Button.new()
	ability_button.text = "ABILITY"
	ability_button.custom_minimum_size = Vector2(120, 58)
	ability_button.anchor_left = 1.0
	ability_button.anchor_top = 1.0
	ability_button.anchor_right = 1.0
	ability_button.anchor_bottom = 1.0
	ability_button.offset_left = -270
	ability_button.offset_top = -190
	ability_button.offset_right = -145
	ability_button.offset_bottom = -130
	layer.add_child(ability_button)
	ability_button.pressed.connect(_activate_ability)


	emote_button = Button.new()
	emote_button.text = "EMOTE"
	emote_button.custom_minimum_size = Vector2(110, 55)
	emote_button.anchor_left = 1.0
	emote_button.anchor_top = 1.0
	emote_button.anchor_right = 1.0
	emote_button.anchor_bottom = 1.0
	emote_button.offset_left = -390
	emote_button.offset_top = -110
	emote_button.offset_right = -275
	emote_button.offset_bottom = -55
	layer.add_child(emote_button)
	emote_button.pressed.connect(_open_emote_menu)

	var character_button := Button.new()
	character_button.text = "CHARACTER"
	character_button.custom_minimum_size = Vector2(125, 52)
	character_button.anchor_left = 1.0
	character_button.anchor_right = 1.0
	character_button.offset_left = -150
	character_button.offset_top = 18
	character_button.offset_right = -20
	character_button.offset_bottom = 70
	layer.add_child(character_button)
	character_button.pressed.connect(_open_character_selector)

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
	if player == null or game_over or not game_started:
		return
	fire_timer = maxf(0.0, fire_timer - delta)
	match_elapsed += delta
	total_survival_seconds += delta
	if total_survival_seconds >= 60.0 and not survival_mission_claimed:
		survival_mission_claimed = true
		diamonds += 25
		player_xp += 25
		_save_wallet()
		if achievement_label:
			achievement_label.text = "SURVIVOR MISSION COMPLETE! +25 DIAMONDS"
	if low_health_warning_label:
		low_health_warning_label.text = "LOW HEALTH! USE MEDKIT" if health <= 30 else ""
	if ammo_warning_label:
		ammo_warning_label.text = "LOW AMMO! RELOAD" if ammo <= 5 else ""
	if reload_status_label:
		reload_status_label.text = "RELOADING..." if reloading else "READY"
	hit_feedback_timer = maxf(0.0, hit_feedback_timer - delta)
	if hit_feedback_timer <= 0.0 and combat_feedback_label:
		combat_feedback_label.text = ""
	if match_clock_label:
		match_clock_label.text = "MATCH TIME: %02d:%02d" % [int(match_elapsed) / 60, int(match_elapsed) % 60]
	if minimap_label and is_instance_valid(player):
		minimap_label.text = "MINIMAP\n+----------------+\n| ENEMIES: %d    |\n| X: %d           |\n| Z: %d           |\n+----------------+" % [enemies.size(), int(player.global_position.x), int(player.global_position.z)]
	if zone_warning_label:
		zone_warning_label.text = "WARNING: OUTSIDE SAFE ZONE!" if player.global_position.length() > safe_zone_radius else "SAFE ZONE"
	vehicle_collision_timer = maxf(0.0, vehicle_collision_timer - delta)
	_update_safe_zone(delta)
	if plane_drop_pending:
		_update_plane_drop(delta)
		_update_hud()
		return
	if is_instance_valid(plane_visual):
		_update_plane_drop(delta)
	_update_teammate(delta)
	if player_downed:
		_update_hud()
		return
	_update_airdrop(delta)
	ability_active_timer = maxf(0.0, ability_active_timer - delta)
	ability_cooldown_timer = maxf(0.0, ability_cooldown_timer - delta)
	if ability_button:
		ability_button.disabled = ability_cooldown_timer > 0.0
		ability_button.text = "ABILITY %.0f" % ability_cooldown_timer if ability_cooldown_timer > 0.0 else "ABILITY"
	var input_dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	if move_vector.length() > 0.1:
		input_dir = move_vector
	input_dir = input_dir.normalized()
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	stamina = minf(100.0, stamina + (12.0 if not sprinting else 0.0) * delta)
	sliding_timer = maxf(0.0, sliding_timer - delta)
	ping_timer = maxf(0.0, ping_timer - delta)
	if ping_timer <= 0.0 and is_instance_valid(ping_marker):
		ping_marker.queue_free()
		ping_marker = null
	speed_boost_timer = maxf(0.0, speed_boost_timer - delta)
	damage_boost_timer = maxf(0.0, damage_boost_timer - delta)
	shield_boost_timer = maxf(0.0, shield_boost_timer - delta)
	smoke_cloud_timer = maxf(0.0, smoke_cloud_timer - delta)
	var speed_multiplier := 1.8 if (str(selected_character.get("ability_type", "")) == "speed_burst" and ability_active_timer > 0.0) or speed_boost_timer > 0.0 else 1.0
	if sprinting and stamina > 0.0 and direction.length() > 0.1 and not crouching:
		speed_multiplier *= 1.65
		stamina = maxf(0.0, stamina - 22.0 * delta)
	if crouching:
		speed_multiplier *= 0.5
	if sliding_timer > 0.0:
		speed_multiplier = 2.4
	if in_vehicle:
		speed_multiplier = 2.8
	player.velocity.x = direction.x * MOVE_SPEED * speed_multiplier
	player.velocity.z = direction.z * MOVE_SPEED * speed_multiplier
	if landing_in_progress:
		player.velocity.y = -PARACHUTE_DESCENT_SPEED
	elif sliding_timer > 0.0:
		player.velocity.y = 0.0
	elif not player.is_on_floor():
		player.velocity.y -= 20.0 * delta
	else:
		player.velocity.y = 0.0
	# Movement and action state are handled before collision resolution.
	var position_before_move := player.global_position
	player.move_and_slide()
	_send_online_player_state(delta)
	distance_travelled += position_before_move.distance_to(player.global_position)
	if landing_in_progress and player.is_on_floor():
		_finish_landing()
	if in_vehicle and is_instance_valid(vehicle):
		vehicle.global_position = player.global_position + Vector3(0, -0.55, 0)
		if direction.length() > 0.1:
			vehicle.rotation.y = atan2(direction.x, direction.z)
			_check_vehicle_collision()

	if Input.is_action_just_pressed("ui_accept"):
		_fire()
	if Input.is_key_pressed(KEY_R):
		if not reloading and ammo < int(weapon_catalog[active_weapon_index].get("magazine", MAX_AMMO)):
			_reload()
	_update_enemy_ai(delta)
	_update_hud()

func _update_enemy_ai(delta: float) -> void:
	if player_downed or enemies.is_empty() or training_mode:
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
			var incoming_damage := ENEMY_DAMAGE
			if smoke_cloud_timer > 0.0:
				continue
			if shield_boost_timer > 0.0:
				incoming_damage = int(ceil(float(incoming_damage) * 0.5))
			if helmet_durability > 0:
				var helmet_absorb := mini(helmet_durability, int(ceil(float(incoming_damage) * 0.2)))
				helmet_durability -= helmet_absorb
				incoming_damage -= helmet_absorb
			if armor > 0:
				var absorbed := mini(armor, int(ceil(float(incoming_damage) * 0.5)))
				armor -= absorbed
				incoming_damage -= absorbed
			if str(selected_character.get("ability_type", "")) == "samurai_guard" and ability_active_timer > 0.0:
				incoming_damage = maxi(1, int(ceil(float(ENEMY_DAMAGE) * 0.5)))
			damage_received_total += incoming_damage
			health = maxi(0, health - incoming_damage)
			enemy_attack_timer = ENEMY_ATTACK_DELAY
			if health <= 0:
				player_downed = true
				revive_timer = 0.0
				message_label.text = "YOU ARE DOWN! TEAMMATE IS RESCUING YOU"
				return


func _toggle_pause() -> void:
	if game_over or (not game_started and not match_paused):
		return
	match_paused = not match_paused
	game_started = not match_paused
	pause_button.text = "RESUME" if match_paused else "PAUSE"
	message_label.text = "MATCH PAUSED" if match_paused else "MATCH RESUMED"

func _jump_player() -> void:
	if not game_started or game_over or landing_in_progress or not player.is_on_floor():
		return
	player.velocity.y = 8.0
	message_label.text = "JUMP!"

func _toggle_crouch() -> void:
	if not game_started or game_over or sliding_timer > 0.0:
		return
	crouching = not crouching
	message_label.text = "CROUCH MODE" if crouching else "STANDING"

func _slide_player() -> void:
	if not game_started or game_over or landing_in_progress or not player.is_on_floor() or stamina < 20.0:
		message_label.text = "NEED 20 STAMINA TO SLIDE"
		return
	stamina -= 20.0
	crouching = true
	sliding_timer = 0.8
	message_label.text = "SLIDING!"

func _melee_attack() -> void:
	if not game_started or game_over or landing_in_progress:
		return
	var nearest: Node3D = null
	var nearest_distance := 2.5
	for enemy in enemies:
		if is_instance_valid(enemy):
			var distance := player.global_position.distance_to(enemy.global_position)
			if distance < nearest_distance:
				nearest = enemy
				nearest_distance = distance
	if nearest == null:
		message_label.text = "NO ENEMY CLOSE ENOUGH"
		return
	var remaining_hp := maxi(0, int(nearest.get_meta("hp", 100)) - 25)
	nearest.set_meta("hp", remaining_hp)
	message_label.text = "MELEE HIT! -25 HP"
	if remaining_hp <= 0:
		if training_mode:
			nearest.set_meta("hp", 100)
			nearest.position = Vector3(randf_range(-18, 18), 0.95, randf_range(-22, -8))
		else:
			enemies.erase(nearest)
			nearest.queue_free()
		eliminations += 1
		if kill_feed:
			kill_feed.text = "MELEE ELIMINATION +10 DIAMONDS"
		diamonds += 10
		_save_wallet()
	_update_hud()

func _place_ping() -> void:
	if not game_started or game_over:
		return
	if is_instance_valid(ping_marker):
		ping_marker.queue_free()
	ping_marker = MeshInstance3D.new()
	var ping_mesh := CylinderMesh.new()
	ping_mesh.top_radius = 0.65
	ping_mesh.bottom_radius = 0.65
	ping_mesh.height = 0.12
	ping_marker.mesh = ping_mesh
	var ping_mat := StandardMaterial3D.new()
	ping_mat.albedo_color = Color(1.0, 0.75, 0.05)
	ping_mat.emission_enabled = true
	ping_mat.emission = Color(1.0, 0.55, 0.0)
	ping_marker.material_override = ping_mat
	ping_marker.position = player.global_position + Vector3(0, 0.12, -8)
	add_child(ping_marker)
	ping_timer = 10.0
	message_label.text = "LOCATION PINGED FOR 10 SECONDS"

func _fire() -> void:
	if game_over or not game_started or landing_in_progress or reloading or fire_timer > 0.0:
		return
	var weapon: Dictionary = weapon_catalog[active_weapon_index]
	if ammo <= 0:
		message_label.text = "OUT OF AMMO - RELOAD!"
		return
	ammo -= 1
	shots_fired += 1
	weapon_magazines[active_weapon_index] = ammo
	fire_timer = float(weapon.get("cooldown", FIRE_COOLDOWN))
	var closest: Node3D = null
	var best_distance := float(weapon.get("range", FIRE_RANGE))
	for enemy in enemies:
		if is_instance_valid(enemy):
			var distance := player.global_position.distance_to(enemy.global_position)
			if distance < best_distance:
				best_distance = distance
				closest = enemy
	if closest != null:
		shots_hit += 1
		var is_headshot := randf() < 0.20
		var base_damage := int(weapon.get("damage", 25))
		var applied_damage := base_damage * 2 if is_headshot else base_damage
		if damage_boost_timer > 0.0:
			applied_damage = int(ceil(float(applied_damage) * 1.5))
		applied_damage = int(ceil(float(applied_damage) * (1.0 + float(weapon_damage_level) * 0.1)))
		damage_dealt_total += applied_damage
		var remaining_hp := maxi(0, int(closest.get_meta("hp", 100)) - applied_damage)
		if combat_feedback_label:
			combat_feedback_label.text = "✦ HIT! -%d HP" % applied_damage
			if damage_popup_label:
				damage_popup_label.text = "-%d" % applied_damage
				get_tree().create_timer(0.8).timeout.connect(func(): if is_instance_valid(damage_popup_label): damage_popup_label.text = "")
			hit_feedback_timer = 0.8
		closest.set_meta("hp", remaining_hp)
		if is_headshot:
			headshot_count += 1
		if remaining_hp <= 0:
			if training_mode:
				closest.set_meta("hp", 100)
				closest.position = Vector3(randf_range(-18, 18), 0.95, randf_range(-22, -8))
			else:
				enemies.erase(closest)
				closest.queue_free()
			eliminations += 1
			if match_elapsed - last_kill_time <= 5.0:
				kill_streak += 1
				multi_kill_count += 1
			else:
				kill_streak = 1
				multi_kill_count = 1
			last_kill_time = match_elapsed
			best_kill_streak = maxi(best_kill_streak, kill_streak)
			if eliminations == 1 and not first_blood_claimed:
				first_blood_claimed = true
				diamonds += 15
				if achievement_label:
					achievement_label.text = "FIRST BLOOD! +15 DIAMONDS"
			var kill_reward := 10
			if kill_streak >= 3:
				kill_reward += 5
			if is_headshot:
				kill_reward += 5
				headshot_bonus_diamonds += 5
			diamonds += kill_reward
			player_xp += 25
			if player_xp >= xp_to_next_level:
				player_xp -= xp_to_next_level
				player_level += 1
				xp_to_next_level += 50
				if achievement_label:
					achievement_label.text = "LEVEL UP! LEVEL %d" % player_level
					get_tree().create_timer(2.0).timeout.connect(func(): if is_instance_valid(achievement_label): achievement_label.text = "")
			_save_wallet()
			if eliminations >= 5 and not achievement_unlocked:
				achievement_unlocked = true
				if achievement_label:
					achievement_label.text = "ACHIEVEMENT UNLOCKED: 5 ELIMINATIONS!"
			if kill_feed:
				kill_feed.text = "KILL STREAK x%d | %s" % [kill_streak, "MULTI-KILL!" if multi_kill_count >= 2 else "ELIMINATION"]
			message_label.text = "%s! TARGET ELIMINATED +10 DIAMONDS" % ("HEADSHOT" if is_headshot else "BODY SHOT")
			if kill_feed:
				kill_feed.text = "ELIMINATED TARGET +10 DIAMONDS"
		else:
			message_label.text = "%s %s! -%d HP | ENEMY HP: %d" % [str(weapon.get("name", "WEAPON")), "HEADSHOT" if is_headshot else "BODY HIT", applied_damage, remaining_hp]
	else:
		message_label.text = "NO ENEMY IN RANGE"
	if enemies.is_empty() and not training_mode:
		_end_game(true)
	_update_hud()

func _switch_weapon() -> void:
	if weapon_catalog.is_empty():
		return
	weapon_magazines[active_weapon_index] = ammo
	active_weapon_index = (active_weapon_index + 1) % weapon_catalog.size()
	var weapon: Dictionary = weapon_catalog[active_weapon_index]
	ammo = weapon_magazines[active_weapon_index]
	if weapon_button:
		weapon_button.text = str(weapon.get("name", "WEAPON"))
	message_label.text = "EQUIPPED: %s" % str(weapon.get("name", "WEAPON"))
	_update_hud()

func _toggle_scope() -> void:
	if not game_started or game_over or player_camera == null:
		return
	scope_enabled = not scope_enabled
	player_camera.fov = SCOPE_CAMERA_FOV if scope_enabled else NORMAL_CAMERA_FOV
	message_label.text = "SCOPE ZOOM x2" if scope_enabled else "SCOPE OFF"
	for child in get_children():
		if child is CanvasLayer:
			for control in child.get_children():
				if control is Button and (control.text == "SCOPE x1" or control.text == "SCOPE x2"):
					control.text = "SCOPE x2" if scope_enabled else "SCOPE x1"
	_update_hud()

func _use_medkit() -> void:
	if not game_started or game_over or medkits <= 0 or health >= PLAYER_HP:
		message_label.text = "NO MEDKIT NEEDED OR AVAILABLE"
		return
	medkits -= 1
	medkits_used_total += 1
	health = mini(PLAYER_HP, health + 40)
	message_label.text = "MEDKIT USED: +40 HP"
	_update_hud()

func _throw_grenade() -> void:
	if not game_started or game_over or grenades <= 0:
		message_label.text = "NO GRENADE AVAILABLE"
		return
	grenades -= 1
	grenades_thrown_total += 1
	var hit_count := 0
	for enemy in enemies.duplicate():
		if is_instance_valid(enemy) and player.global_position.distance_to(enemy.global_position) <= 12.0:
			enemies.erase(enemy)
			enemy.queue_free()
			hit_count += 1
	if hit_count > 0:
		eliminations += hit_count
		grenade_eliminations_total += hit_count
		best_kill_streak = maxi(best_kill_streak, hit_count)
		if not first_blood_claimed and hit_count > 0:
			first_blood_claimed = true
			diamonds += 15
		diamonds += hit_count * 10
		_save_wallet()
	message_label.text = "GRENADE HIT: %d ENEMY(IES)" % hit_count
	if enemies.is_empty() and not training_mode:
		_end_game(true)
	_update_hud()

func _reload() -> void:
	var magazine_size := int(weapon_catalog[active_weapon_index].get("magazine", MAX_AMMO)) + extended_mag_level * 5
	if game_over or not game_started or reloading or ammo >= magazine_size or reserve_ammo <= 0:
		if reserve_ammo <= 0:
			message_label.text = "NO RESERVE AMMO - FIND AN AMMO CRATE"
		return
	reloading = true
	message_label.text = "RELOADING..."
	await get_tree().create_timer(1.2).timeout
	if not game_over and game_started:
		var bullets_needed := magazine_size - ammo
		var bullets_loaded := mini(bullets_needed, reserve_ammo)
		ammo += bullets_loaded
		reserve_ammo -= bullets_loaded
		weapon_magazines[active_weapon_index] = ammo
		reloading = false
		message_label.text = "RELOADED: +%d" % bullets_loaded
		_update_hud()
	else:
		reloading = false

func _spawn_ammo_pickups() -> void:
	var pickup_positions := [Vector3(2, 0.55, 8), Vector3(-10, 0.55, 2), Vector3(14, 0.55, -12), Vector3(-18, 0.55, -18)]
	for i in range(pickup_positions.size()):
		var pickup := Node3D.new()
		pickup.name = "AmmoCrate_%d" % (i + 1)
		pickup.position = pickup_positions[i]
		var crate := MeshInstance3D.new()
		var crate_mesh := BoxMesh.new()
		crate_mesh.size = Vector3(1.0, 0.8, 1.0)
		crate.mesh = crate_mesh
		var crate_material := StandardMaterial3D.new()
		crate_material.albedo_color = Color(0.95, 0.68, 0.12)
		crate_material.emission_enabled = true
		crate_material.emission = Color(0.35, 0.2, 0.02)
		crate.material_override = crate_material
		pickup.add_child(crate)
		add_child(pickup)
		ammo_pickups.append(pickup)

func _pickup_ammo() -> void:
	if not game_started or game_over:
		return
	var nearest: Node3D = null
	var nearest_distance := 3.0
	for pickup in ammo_pickups:
		if is_instance_valid(pickup):
			var distance := player.global_position.distance_to(pickup.global_position)
			if distance <= nearest_distance:
				nearest_distance = distance
				nearest = pickup
	if nearest == null:
		message_label.text = "MOVE CLOSER TO AN AMMO CRATE"
		return
	reserve_ammo = mini(reserve_ammo_capacity, reserve_ammo + 30)
	ammo_crates_collected += 1
	ammo_pickups.erase(nearest)
	nearest.queue_free()
	message_label.text = "AMMO PICKED UP: +30 RESERVE"
	_update_hud()


func _spawn_ground_loot() -> void:
	if loot_spawned or training_mode:
		return
	loot_spawned = true
	var loot_kinds := ["WEAPON", "MEDKIT", "GRENADE", "ARMOR", "HELMET", "BACKPACK", "AMMO", "SPEED", "DAMAGE", "SHIELD", "SMOKE", "ARMOR_KIT", "HELMET_KIT", "EXT_MAG", "WEAPON_UPGRADE"]
	for i in range(loot_kinds.size()):
		var kind: String = loot_kinds[i]
		var loot := Node3D.new()
		loot.name = "GroundLoot_%02d" % (i + 1)
		var angle := randf_range(0.0, TAU)
		var distance := randf_range(4.0, 20.0)
		loot.position = player.global_position + Vector3(cos(angle) * distance, 0.55, sin(angle) * distance)
		loot.set_meta("kind", kind)
		loot.set_meta("value", randi_range(0, weapon_catalog.size() - 1) if kind == "WEAPON" else 0)
		var rarity_roll := randf()
		var rarity := "COMMON" if rarity_roll < 0.55 else ("RARE" if rarity_roll < 0.82 else ("EPIC" if rarity_roll < 0.96 else "LEGENDARY"))
		loot.set_meta("rarity", rarity)
		var mesh_instance := MeshInstance3D.new()
		var material := StandardMaterial3D.new()
		var loot_mesh: Mesh
		match kind:
			"WEAPON":
				var weapon_box := BoxMesh.new()
				weapon_box.size = Vector3(0.9, 0.22, 0.35)
				loot_mesh = weapon_box
				material.albedo_color = Color(0.85, 0.78, 0.18)
			"MEDKIT":
				var med_box := BoxMesh.new()
				med_box.size = Vector3(0.65, 0.5, 0.65)
				loot_mesh = med_box
				material.albedo_color = Color(0.9, 0.12, 0.12)
			"GRENADE":
				var grenade_mesh := SphereMesh.new()
				grenade_mesh.radius = 0.28
				grenade_mesh.height = 0.56
				loot_mesh = grenade_mesh
				material.albedo_color = Color(0.18, 0.42, 0.18)
			"ARMOR":
				var armor_box := BoxMesh.new()
				armor_box.size = Vector3(0.65, 0.7, 0.28)
				loot_mesh = armor_box
				material.albedo_color = Color(0.12, 0.42, 0.9)
			"HELMET":
				var helmet_mesh := SphereMesh.new()
				helmet_mesh.radius = 0.36
				helmet_mesh.height = 0.42
				loot_mesh = helmet_mesh
				material.albedo_color = Color(0.72, 0.74, 0.78)
			"BACKPACK":
				var pack_box := BoxMesh.new()
				pack_box.size = Vector3(0.55, 0.7, 0.35)
				loot_mesh = pack_box
				material.albedo_color = Color(0.65, 0.28, 0.12)
			"AMMO", "ARMOR_KIT", "HELMET_KIT", "EXT_MAG", "WEAPON_UPGRADE":
				var ammo_box := BoxMesh.new()
				ammo_box.size = Vector3(0.7, 0.35, 0.45)
				loot_mesh = ammo_box
				material.albedo_color = Color(0.95, 0.68, 0.12)
			"SPEED":
				var speed_orb := SphereMesh.new()
				speed_orb.radius = 0.32
				speed_orb.height = 0.64
				loot_mesh = speed_orb
				material.albedo_color = Color(0.1, 0.85, 1.0)
			"DAMAGE":
				var damage_orb := SphereMesh.new()
				damage_orb.radius = 0.32
				damage_orb.height = 0.64
				loot_mesh = damage_orb
				material.albedo_color = Color(1.0, 0.25, 0.12)
			"SHIELD":
				var shield_orb := SphereMesh.new()
				shield_orb.radius = 0.32
				shield_orb.height = 0.64
				loot_mesh = shield_orb
				material.albedo_color = Color(0.2, 0.45, 1.0)
			"SMOKE":
				var smoke_orb := SphereMesh.new()
				smoke_orb.radius = 0.32
				smoke_orb.height = 0.64
				loot_mesh = smoke_orb
				material.albedo_color = Color(0.72, 0.75, 0.8)
		mesh_instance.mesh = loot_mesh
		material.emission_enabled = true
		var rarity_color: Color = Color(0.7, 0.7, 0.7) if rarity == "COMMON" else (Color(0.15, 0.55, 1.0) if rarity == "RARE" else (Color(0.7, 0.2, 1.0) if rarity == "EPIC" else Color(1.0, 0.65, 0.08)))
		material.emission = rarity_color * 0.35
		mesh_instance.material_override = material
		loot.add_child(mesh_instance)
		add_child(loot)
		loot_items.append(loot)

func _pickup_ground_loot() -> void:
	if not game_started or game_over or landing_in_progress:
		return
	var nearest: Node3D = null
	var nearest_distance := 3.2
	for loot in loot_items:
		if is_instance_valid(loot):
			var distance := player.global_position.distance_to(loot.global_position)
			if distance <= nearest_distance:
				nearest_distance = distance
				nearest = loot
	if nearest == null:
		message_label.text = "MOVE CLOSER TO LOOT"
		return
	var kind := str(nearest.get_meta("kind", ""))
	ground_loot_collected += 1
	match kind:
		"WEAPON":
			weapon_magazines[active_weapon_index] = ammo
			active_weapon_index = int(nearest.get_meta("value", 0))
			ammo = weapon_magazines[active_weapon_index]
			message_label.text = "WEAPON LOOTED: %s" % str(weapon_catalog[active_weapon_index].get("name", "WEAPON"))
		"MEDKIT":
			medkits = mini(5, medkits + 1)
			message_label.text = "MEDKIT LOOTED"
		"GRENADE":
			grenades = mini(5, grenades + 1)
			message_label.text = "GRENADE LOOTED"
		"ARMOR":
			armor = mini(100, armor + 25)
			message_label.text = "ARMOR VEST: +25 ARMOR"
		"HELMET":
			helmet_durability = mini(100, helmet_durability + 50)
			message_label.text = "HELMET EQUIPPED: 50 DURABILITY"
		"BACKPACK":
			backpack_level = mini(3, backpack_level + 1)
			reserve_ammo_capacity = 180 + backpack_level * 60
			message_label.text = "BACKPACK LEVEL %d: AMMO CAPACITY %d" % [backpack_level, reserve_ammo_capacity]
		"AMMO":
			reserve_ammo = mini(reserve_ammo_capacity, reserve_ammo + 30)
			message_label.text = "AMMO LOOTED: +30 RESERVE"
		"SPEED":
			speed_boost_timer = 15.0
			message_label.text = "SPEED BOOST: 15 SECONDS"
		"DAMAGE":
			damage_boost_timer = 15.0
			message_label.text = "DAMAGE BOOST: 15 SECONDS"
		"SHIELD":
			shield_boost_timer = 15.0
			message_label.text = "SHIELD BOOST: 15 SECONDS"
		"SMOKE":
			smoke_grenades = mini(5, smoke_grenades + 1)
			message_label.text = "SMOKE GRENADE PICKED UP"
		"ARMOR_KIT":
			armor_repair_kits = mini(5, armor_repair_kits + 1)
			message_label.text = "ARMOR REPAIR KIT PICKED UP"
		"HELMET_KIT":
			helmet_durability = mini(100, helmet_durability + 50)
			message_label.text = "HELMET REPAIRED: +50"
		"EXT_MAG":
			extended_mag_level = mini(3, extended_mag_level + 1)
			message_label.text = "EXTENDED MAG LEVEL %d" % extended_mag_level
		"WEAPON_UPGRADE":
			weapon_damage_level = mini(3, weapon_damage_level + 1)
			message_label.text = "WEAPON DAMAGE UPGRADE LEVEL %d" % weapon_damage_level
	loot_items.erase(nearest)
	nearest.queue_free()
	_update_hud()


func _use_smoke_grenade() -> void:
	if not game_started or game_over or smoke_grenades <= 0:
		message_label.text = "NO SMOKE GRENADE"
		return
	smoke_grenades -= 1
	smoke_cloud_timer = 5.0
	var cloud := MeshInstance3D.new()
	var cloud_mesh := SphereMesh.new()
	cloud_mesh.radius = 4.0
	cloud_mesh.height = 5.0
	cloud.mesh = cloud_mesh
	cloud.position = player.global_position + Vector3(0, 2.0, 0)
	var cloud_material := StandardMaterial3D.new()
	cloud_material.albedo_color = Color(0.72, 0.75, 0.8, 0.48)
	cloud_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cloud.material_override = cloud_material
	add_child(cloud)
	get_tree().create_timer(5.0).timeout.connect(func(): if is_instance_valid(cloud): cloud.queue_free())
	message_label.text = "SMOKE COVER ACTIVE: 5 SECONDS"
	_update_hud()

func _repair_armor() -> void:
	if not game_started or game_over or armor_repair_kits <= 0 or armor >= 100:
		message_label.text = "NO ARMOR REPAIR NEEDED OR AVAILABLE"
		return
	armor_repair_kits -= 1
	armor = mini(100, armor + 40)
	message_label.text = "ARMOR REPAIRED: +40"
	_update_hud()

func _end_game(won: bool) -> void:
	game_over = true
	message_label.text = "YOU WIN!" if won else "GAME OVER"
	if won and not match_reward_claimed:
		match_reward_claimed = true
		var survival_bonus := int(total_survival_seconds / 30.0) * 2
		diamonds += 50 + survival_bonus
		player_xp += 50
		_save_wallet()
		message_label.text = "VICTORY! +%d DIAMONDS" % (50 + survival_bonus)
	var restart_button := get_meta("restart_button") as Button
	restart_button.visible = true
	_update_hud()

func _restart_game() -> void:
	get_tree().reload_current_scene()

func _cycle_drop_location() -> void:
	if not plane_drop_pending:
		return
	drop_location_index = (drop_location_index + 1) % drop_locations.size()
	_update_drop_location_button()
	message_label.text = "DROP ZONE SELECTED: " + str(drop_locations[drop_location_index]["name"])

func _update_drop_location_button() -> void:
	if drop_location_button:
		drop_location_button.text = "DROP: " + str(drop_locations[drop_location_index]["name"])

func _update_hud() -> void:
	if hud_label:
		hud_label.text = "SURVIVAL KING\\nLEVEL: %d  XP: %d/%d\\nDISTANCE: %.0fm  BEST STREAK: %d\\nLOOT: %d  AMMO CRATES: %d\\nDAMAGE TAKEN: %d  MEDKITS: %d\\nGRENADES: %d  GRENADE KILLS: %d\\nKILLS: %d  STREAK: %d\\nACCURACY: %.0f%%  DAMAGE: %d\\nCOMPASS: %s\\nSTAMINA: %.0f%%\\nMOVE: %s\\nSAFE ZONE: %.0fm\\nAIR DROP: %s\\nTEAMMATE REVIVES: %d\\nHELMET: %d\\nBACKPACK: %d (AMMO CAP %d)\\nSTATUS: %s\\nLANDING: %s\\nDROP: %s\\nWEAPON: %s\\nSKIN: %s\\nVEHICLE: %s HP %d\\nREPAIR KITS: %d\\nBOOSTS: S%.0f D%.0f SH%.0f\\nSMOKE: %d ARMOR KITS: %d\\nUPGRADES: W%d MAG%d\\nSCOPE: %s\\nHP: %d   ARMOR: %d\\nAMMO: %d / %d   MEDKIT: %d\\nGRENADES: %d   ELIMS: %d\\nHEADSHOTS: %d   ENEMIES: %d\\nDIAMONDS: %d" % [player_level, player_xp, xp_to_next_level, distance_travelled, best_kill_streak, ground_loot_collected, ammo_crates_collected, damage_received_total, medkits_used_total, grenades_thrown_total, grenade_eliminations_total, eliminations, kill_streak, (float(shots_hit) / float(maxi(1, shots_fired))) * 100.0, damage_dealt_total, "N" if absf(player.rotation.y) < 0.785 else ("E" if player.rotation.y > 0.785 and player.rotation.y < 2.356 else ("S" if absf(player.rotation.y) >= 2.356 else "W")), stamina, "SLIDING" if sliding_timer > 0.0 else ("CROUCH" if crouching else ("SPRINT" if sprinting and stamina > 0.0 else "NORMAL")), safe_zone_radius, "COLLECTED" if airdrop_collected else ("AVAILABLE" if airdrop_spawned else "%ds" % int(maxf(0.0, AIRDROP_SPAWN_SECONDS - airdrop_elapsed))), teammate_revives, helmet_durability, backpack_level, reserve_ammo_capacity, "DOWNED" if player_downed else "ACTIVE", "PARACHUTING" if landing_in_progress else "LANDED", "PLANE" if plane_drop_pending else ("AIRBORNE" if landing_in_progress else "COMPLETE"), str(drop_locations[drop_location_index]["name"]), str(weapon_catalog[active_weapon_index].get("name", "WEAPON")), str(weapon_skins[weapon_skin_index].get("name", "DEFAULT")), "DRIVING" if in_vehicle else "ON FOOT", vehicle_health, repair_kits, speed_boost_timer, damage_boost_timer, shield_boost_timer, smoke_grenades, armor_repair_kits, weapon_damage_level, extended_mag_level, "2X" if scope_enabled else "OFF", health, armor, ammo, reserve_ammo, medkits, grenades, eliminations, headshot_count, enemies.size(), diamonds]


func _load_character_catalog() -> void:
	var file := FileAccess.open("res://data/characters.json", FileAccess.READ)
	if file == null:
		push_error("Character roster file could not be opened.")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and parsed.get("characters", []) is Array:
		character_catalog = parsed.get("characters", [])
	if not character_catalog.is_empty():
		selected_character = character_catalog[0]

func _build_character_selector() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CharacterSelectionLayer"
	add_child(layer)

	character_selector = PanelContainer.new()
	character_selector.anchor_left = 0.025
	character_selector.anchor_top = 0.035
	character_selector.anchor_right = 0.49
	character_selector.anchor_bottom = 0.965
	layer.add_child(character_selector)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	character_selector.add_child(layout)

	var heading := Label.new()
	heading.text = "SURVIVAL KING\nBATTLE LOBBY"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 27)
	layout.add_child(heading)

	character_status_label = Label.new()
	character_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(character_status_label)

	var lobby_hint := Label.new()
	lobby_hint.text = "Choose a fighter and battle map. Your 3D fighter is previewed beside this panel."
	lobby_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(lobby_hint)

	var online_heading := Label.new()
	online_heading.text = "ONLINE MULTIPLAYER (INTERNET)"
	online_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	online_heading.add_theme_font_size_override("font_size", 19)
	layout.add_child(online_heading)
	network_address_input = LineEdit.new()
	network_address_input.placeholder_text = "Public server IP or domain"
	network_address_input.text = ""
	network_address_input.custom_minimum_size = Vector2(250, 42)
	layout.add_child(network_address_input)
	network_port_input = LineEdit.new()
	network_port_input.placeholder_text = "UDP Port (default 2456)"
	network_port_input.text = str(ONLINE_PORT)
	network_port_input.custom_minimum_size = Vector2(250, 38)
	layout.add_child(network_port_input)
	var online_join_button := Button.new()
	online_join_button.text = "JOIN ONLINE SERVER"
	online_join_button.custom_minimum_size = Vector2(210, 48)
	online_join_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	online_join_button.pressed.connect(_join_online_server)
	layout.add_child(online_join_button)
	network_status_label = Label.new()
	network_status_label.text = "OFFLINE - PUBLIC SERVER REQUIRED"
	network_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	network_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(network_status_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)

	for character in character_catalog:
		if not character is Dictionary:
			continue
		var choice := Button.new()
		choice.text = "%02d  %s\n%s" % [int(character.get("id", 0)), str(character.get("name", "Fighter")), str(character.get("gender", "" )).capitalize()]
		choice.custom_minimum_size = Vector2(150, 58)
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.pressed.connect(_select_character.bind(character))
		grid.add_child(choice)

	var map_heading := Label.new()
	map_heading.text = "CHOOSE BATTLE MAP"
	map_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_heading.add_theme_font_size_override("font_size", 20)
	layout.add_child(map_heading)

	map_status_label = Label.new()
	map_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(map_status_label)

	var map_grid := GridContainer.new()
	map_grid.columns = 2
	map_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_grid.add_theme_constant_override("h_separation", 6)
	map_grid.add_theme_constant_override("v_separation", 4)
	layout.add_child(map_grid)
	var map_catalog: Array[Dictionary] = [
		{"id": 1, "name": "Bermuda", "theme": "Tropical island", "ground": "#386b3b", "sky": "#6aa8d1"},
		{"id": 2, "name": "Purgatory", "theme": "Green highlands", "ground": "#52734a", "sky": "#9bb7c7"},
		{"id": 3, "name": "Kalahari", "theme": "Desert canyon", "ground": "#a77b43", "sky": "#d8a56e"},
		{"id": 4, "name": "NeXTerra", "theme": "Futuristic city", "ground": "#344e68", "sky": "#687fbb"},
		{"id": 5, "name": "Solara", "theme": "Sunny coast", "ground": "#b59a55", "sky": "#e3bd82"},
		{"id": 6, "name": "Alpine", "theme": "Snow mountains", "ground": "#a9c2cc", "sky": "#b7d0e6"},
		{"id": 7, "name": "Bermuda Remastered", "theme": "Island ruins", "ground": "#536b45", "sky": "#7aa6bd"}
	]
	for battle_map in map_catalog:
		var map_button := Button.new()
		map_button.text = "%d. %s" % [int(battle_map.id), str(battle_map.name)]
		map_button.custom_minimum_size = Vector2(150, 48)
		map_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		map_button.pressed.connect(_select_map.bind(battle_map))
		map_grid.add_child(map_button)
	_update_map_status()

	var lobby_actions := GridContainer.new()
	lobby_actions.columns = 3
	lobby_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(lobby_actions)
	for section in ["DIAMONDS", "STORE", "COLLECTION", "SETTINGS"]:
		var section_button := Button.new()
		section_button.text = section
		section_button.custom_minimum_size = Vector2(88, 44)
		section_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		section_button.pressed.connect(_open_lobby_section.bind(section))
		lobby_actions.add_child(section_button)

	var training_button := Button.new()
	training_button.text = "TRAINING GROUND"
	training_button.custom_minimum_size = Vector2(180, 48)
	training_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	training_button.pressed.connect(_start_training)
	layout.add_child(training_button)

	var start_button := Button.new()
	start_button.text = "START MATCH"
	start_button.custom_minimum_size = Vector2(180, 58)
	start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_button.pressed.connect(_start_match)
	layout.add_child(start_button)

	if not selected_character.is_empty():
		_update_character_status()
	_apply_character_look()

func _load_wallet() -> void:
	var wallet := ConfigFile.new()
	var err := wallet.load("user://wallet.cfg")
	if err == OK:
		diamonds = int(wallet.get_value("wallet", "diamonds", 500))
	else:
		diamonds = 500
		_save_wallet()

func _save_wallet() -> void:
	var wallet := ConfigFile.new()
	wallet.set_value("wallet", "diamonds", diamonds)
	wallet.save("user://wallet.cfg")

func _start_training() -> void:
	training_mode = true
	game_over = false
	health = PLAYER_HP
	armor = 50
	medkits = 2
	grenades = 2
	weapon_magazines = [30, 6, 12]
	reserve_ammo = 90
	ammo = weapon_magazines[active_weapon_index]
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.position = Vector3(randf_range(-18, 18), 0.95, randf_range(-22, -8))
	if character_selector:
		character_selector.visible = false
	game_started = true
	message_label.text = "TRAINING GROUND - PRACTICE MODE"
	_update_hud()

func _open_emote_menu() -> void:
	if not game_started or game_over:
		return
	var popup := PopupMenu.new()
	popup.add_item("Wave", 0)
	popup.add_item("Dance", 1)
	popup.add_item("Laugh", 2)
	popup.add_item("Victory", 3)
	add_child(popup)
	popup.id_pressed.connect(_play_emote)
	popup.popup(Rect2i(Vector2i(250, 250), Vector2i(220, 180)))
	popup.popup_hide.connect(popup.queue_free)

func _play_emote(emote_id: int) -> void:
	var names := ["WAVE", "DANCE", "LAUGH", "VICTORY"]
	message_label.text = "EMOTE: " + names[clampi(emote_id, 0, names.size() - 1)]
	if player:
		var tween := create_tween()
		tween.tween_property(player, "rotation:y", player.rotation.y + TAU, 0.65)
		tween.parallel().tween_property(player, "scale", Vector3(1.12, 1.12, 1.12), 0.25)
		tween.tween_property(player, "scale", Vector3.ONE, 0.25)

func _open_lobby_section(section: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "SURVIVAL KING - " + section
	match section:
		"DIAMONDS":
			dialog.dialog_text = "DIAMONDS: %d\\nEarn 10 diamonds for each enemy eliminated. Demo points only; purchases are not connected." % diamonds
		"STORE":
			dialog.dialog_text = "STORE\nCharacter skins and items will be added here. No purchases are active yet."
		"COLLECTION":
			dialog.dialog_text = "COLLECTION\nYour selected fighter: %s\nYour selected map: %s" % [str(selected_character.get("name", "Fighter")), str(selected_map.get("name", "Bermuda"))]
		"SETTINGS":
			dialog.dialog_text = "SETTINGS\nGame settings menu placeholder. Audio and graphics controls are not connected yet."
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.popup_centered()

func _select_map(battle_map: Dictionary) -> void:
	selected_map = battle_map
	if ground_material:
		ground_material.albedo_color = Color(str(selected_map.get("ground", "#386b3b")))
	if world_environment and world_environment.environment:
		world_environment.environment.background_color = Color(str(selected_map.get("sky", "#6aa8d1")))
	var map_id := int(selected_map.get("id", 1))
	for i in range(arena_obstacles.size()):
		var angle := float(i) * TAU / float(maxi(1, arena_obstacles.size())) + float(map_id) * 0.31
		var radius := 14.0 + float((i * 7 + map_id * 5) % 6) * 4.0
		arena_obstacles[i].position = Vector3(cos(angle) * radius, 1.25, sin(angle) * radius)
	for obstacle in arena_obstacles:
		if not is_instance_valid(obstacle):
			continue
		var wall := obstacle.get_child(0) as MeshInstance3D
		if wall and wall.material_override is StandardMaterial3D:
			var mat := wall.material_override as StandardMaterial3D
			mat.albedo_color = Color(str(selected_map.get("ground", "#386b3b"))).darkened(0.22)
		_update_map_status()

func _update_map_status() -> void:
	if map_status_label:
		map_status_label.text = "Selected: %s | %s" % [str(selected_map.get("name", "Bermuda")), str(selected_map.get("theme", ""))]

func _select_character(character: Dictionary) -> void:
	selected_character = character
	_apply_character_look()
	_update_character_status()

func _update_character_status() -> void:
	if character_status_label == null or selected_character.is_empty():
		return
	character_status_label.text = "%s  |  %s  |  Ability concept: %s" % [
		str(selected_character.get("name", "Fighter")),
		str(selected_character.get("role", "Fighter")),
		str(selected_character.get("ability", "No ability"))
	]

func _apply_character_look() -> void:
	if player == null:
		return
	var old_visual := player.get_node_or_null("CharacterVisual")
	if old_visual:
		old_visual.queue_free()
	var visual := Node3D.new()
	visual.name = "CharacterVisual"
	player.add_child(visual)

	var character_id := int(selected_character.get("id", 1))
	var main_color := Color.from_hsv(float((character_id * 17) % 100) / 100.0, 0.62, 0.82)
	var trim_color := Color.from_hsv(float((character_id * 29 + 35) % 100) / 100.0, 0.72, 0.95)
	var skin_color := Color(0.72, 0.52, 0.39)
	var is_female := str(selected_character.get("gender", "male")) == "female"

	var torso := CapsuleMesh.new()
	torso.radius = 0.34 if is_female else 0.39
	torso.height = 0.85
	_add_character_part(visual, "Torso", torso, Vector3(0, 0.0, 0), main_color)

	var head := SphereMesh.new()
	head.radius = 0.22
	head.height = 0.44
	_add_character_part(visual, "Head", head, Vector3(0, 0.67, 0), skin_color)

	var hair := SphereMesh.new()
	hair.radius = 0.225
	hair.height = 0.23
	_add_character_part(visual, "Hair", hair, Vector3(0, 0.83, -0.025), trim_color)

	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.12
	arm_mesh.height = 0.62
	_add_character_part(visual, "LeftArm", arm_mesh, Vector3(-0.43, 0.03, 0), main_color)
	_add_character_part(visual, "RightArm", arm_mesh, Vector3(0.43, 0.03, 0), main_color)

	var leg_mesh := CapsuleMesh.new()
	leg_mesh.radius = 0.14
	leg_mesh.height = 0.68
	_add_character_part(visual, "LeftLeg", leg_mesh, Vector3(-0.19, -0.61, 0), trim_color)
	_add_character_part(visual, "RightLeg", leg_mesh, Vector3(0.19, -0.61, 0), trim_color)

	var shoulder_mesh := BoxMesh.new()
	shoulder_mesh.size = Vector3(0.24, 0.16, 0.34)
	_add_character_part(visual, "ShoulderGear", shoulder_mesh, Vector3(0, 0.33, 0), trim_color)

	var ability_type := str(selected_character.get("ability_type", ""))
	if ability_type == "dj_heal":
		var ear_piece := BoxMesh.new()
		ear_piece.size = Vector3(0.12, 0.22, 0.18)
		_add_character_part(visual, "DJLeftHeadphone", ear_piece, Vector3(-0.22, 0.68, 0), Color(0.05, 0.95, 0.9))
		_add_character_part(visual, "DJRightHeadphone", ear_piece, Vector3(0.22, 0.68, 0), Color(0.05, 0.95, 0.9))
		var chest_light := BoxMesh.new()
		chest_light.size = Vector3(0.38, 0.12, 0.08)
		_add_character_part(visual, "DJNeonChest", chest_light, Vector3(0, 0.1, -0.31), Color(0.95, 0.1, 0.75))
	elif ability_type == "speed_burst":
		var stripe := BoxMesh.new()
		stripe.size = Vector3(0.1, 0.68, 0.08)
		_add_character_part(visual, "RunnerSuitStripe", stripe, Vector3(0.18, 0.02, -0.34), Color(0.95, 0.9, 0.12))
	elif ability_type == "samurai_guard":
		var crest := BoxMesh.new()
		crest.size = Vector3(0.12, 0.38, 0.12)
		_add_character_part(visual, "SamuraiHelmetCrest", crest, Vector3(0, 0.96, 0.02), Color(0.85, 0.12, 0.08))
		var blade := BoxMesh.new()
		blade.size = Vector3(0.08, 0.95, 0.12)
		_add_character_part(visual, "PracticeKatana", blade, Vector3(0.58, -0.12, 0.05), Color(0.72, 0.82, 0.9))

func _add_character_part(parent: Node3D, part_name: String, mesh: Mesh, part_position: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.position = part_position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	part.material_override = material
	parent.add_child(part)

func _open_character_selector() -> void:
	if character_selector:
		character_selector.visible = true
		game_started = false

func _start_match() -> void:
	training_mode = false
	health = PLAYER_HP
	armor = 50
	medkits = 2
	grenades = 2
	weapon_magazines = [30, 6, 12]
	reserve_ammo = 90
	ammo = weapon_magazines[active_weapon_index]
	if character_selector:
		character_selector.visible = false
	game_started = true
	player.velocity = Vector3.ZERO
	_begin_plane_drop()
	_update_hud()


func _activate_ability() -> void:
	if not game_started or game_over:
		return
	if ability_cooldown_timer > 0.0:
		return
	var ability_type := str(selected_character.get("ability_type", ""))
	match ability_type:
		"dj_heal":
			health = mini(PLAYER_HP, health + 30)
			message_label.text = "PULSE HEAL: +30 HP"
		"speed_burst":
			ability_active_timer = 5.0
			message_label.text = "SPEED BURST: 5 SECONDS"
		"samurai_guard":
			ability_active_timer = 5.0
			message_label.text = "SAMURAI GUARD: DAMAGE HALVED"
		_:
			message_label.text = "THIS FIGHTER'S ABILITY IS NOT READY YET"
			return
	ability_cooldown_timer = 15.0
	_update_hud()

 
func _start_dedicated_server() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(ONLINE_PORT, ONLINE_MAX_CLIENTS)
	if err != OK:
		push_error("Online server could not start: " + error_string(err))
		return
	multiplayer.multiplayer_peer = peer
	game_started = true
	print("SURVIVAL KING dedicated server listening on UDP %d for up to %d players" % [ONLINE_PORT, ONLINE_MAX_CLIENTS])

func _join_online_server() -> void:
	if multiplayer.multiplayer_peer != null:
		message_label.text = "ALREADY CONNECTED OR CONNECTING"
		return
	var address := network_address_input.text.strip_edges()
	var port_text := network_port_input.text.strip_edges()
	var port := ONLINE_PORT if port_text.is_empty() else int(port_text)
	if address.is_empty() or port < 1 or port > 65535:
		network_status_label.text = "ENTER A PUBLIC SERVER IP/DOMAIN AND VALID PORT"
		return
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		network_status_label.text = "CONNECTION ERROR: " + error_string(err)
		return
	multiplayer.multiplayer_peer = peer
	network_status_label.text = "CONNECTING TO " + address + ":" + str(port) + " ..."
	message_label.text = "CONNECTING TO ONLINE SERVER"

func _on_network_connected() -> void:
	_rpc_spawn_remote_player(1)
	if network_status_label:
		network_status_label.text = "ONLINE - CONNECTED (PLAYER ID %d)" % multiplayer.get_unique_id()
	message_label.text = "ONLINE SERVER CONNECTED"

func _on_network_connection_failed() -> void:
	multiplayer.multiplayer_peer = null
	if network_status_label:
		network_status_label.text = "CONNECTION FAILED - CHECK SERVER IP, UDP PORT AND INTERNET"
	message_label.text = "ONLINE CONNECTION FAILED"

func _on_network_server_disconnected() -> void:
	multiplayer.multiplayer_peer = null
	_clear_remote_players()
	if network_status_label:
		network_status_label.text = "SERVER DISCONNECTED"
	message_label.text = "SERVER DISCONNECTED"

func _on_network_peer_connected(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	rpc_id(peer_id, "_rpc_spawn_remote_player", 1)
	for existing_id in multiplayer.get_peers():
		if existing_id != peer_id:
			rpc_id(peer_id, "_rpc_spawn_remote_player", existing_id)
	for existing_id in multiplayer.get_peers():
		if existing_id != peer_id:
			rpc_id(existing_id, "_rpc_spawn_remote_player", peer_id)
	print("Online player connected: ", peer_id)

func _on_network_peer_disconnected(peer_id: int) -> void:
	if multiplayer.is_server():
		rpc("_rpc_remove_remote_player", peer_id)

@rpc("authority", "call_remote", "reliable")
func _rpc_spawn_remote_player(peer_id: int) -> void:
	if peer_id == multiplayer.get_unique_id() or remote_players.has(peer_id):
		return
	var avatar := Node3D.new()
	avatar.name = "OnlinePlayer_%d" % peer_id
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.48
	capsule.height = 1.9
	body.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.from_hsv(fposmod(float(peer_id) * 0.137, 1.0), 0.78, 0.95)
	body.material_override = material
	avatar.add_child(body)
	avatar.position = Vector3(float(peer_id % 7) * 2.0 - 6.0, 0.95, -6.0)
	add_child(avatar)
	remote_players[peer_id] = avatar

@rpc("authority", "call_remote", "unreliable")
func _rpc_update_remote_player(peer_id: int, position: Vector3, rotation_y: float) -> void:
	if peer_id == multiplayer.get_unique_id():
		return
	if not remote_players.has(peer_id):
		_rpc_spawn_remote_player(peer_id)
	var avatar: Node3D = remote_players.get(peer_id)
	if is_instance_valid(avatar):
		avatar.global_position = avatar.global_position.lerp(position, 0.65)
		avatar.rotation.y = rotation_y

@rpc("authority", "call_remote", "reliable")
func _rpc_remove_remote_player(peer_id: int) -> void:
	if remote_players.has(peer_id):
		var avatar: Node3D = remote_players[peer_id]
		if is_instance_valid(avatar):
			avatar.queue_free()
		remote_players.erase(peer_id)

@rpc("any_peer", "unreliable")
func _rpc_submit_player_state(peer_id: int, position: Vector3, rotation_y: float) -> void:
	if not multiplayer.is_server() or multiplayer.get_remote_sender_id() != peer_id:
		return
	var safe_position := Vector3(clampf(position.x, -48.0, 48.0), clampf(position.y, 0.0, 30.0), clampf(position.z, -48.0, 48.0))
	rpc("_rpc_update_remote_player", peer_id, safe_position, rotation_y)

func _send_online_player_state(delta: float) -> void:
	if multiplayer.multiplayer_peer == null or multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	network_sync_timer += delta
	if network_sync_timer < 0.1 or not is_instance_valid(player):
		return
	network_sync_timer = 0.0
	if multiplayer.is_server():
		# Server is authoritative for its own avatar and broadcasts it to clients.
		rpc("_rpc_update_remote_player", 1, player.global_position, player.rotation.y)
	else:
		rpc_id(1, "_rpc_submit_player_state", multiplayer.get_unique_id(), player.global_position, player.rotation.y)

func _clear_remote_players() -> void:
	for peer_id in remote_players.keys():
		var avatar: Node3D = remote_players[peer_id]
		if is_instance_valid(avatar):
			avatar.queue_free()
	remote_players.clear()
