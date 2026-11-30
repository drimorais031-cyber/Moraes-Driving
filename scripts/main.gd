extends Node3D

const TRACK_POINTS := 96
const TRACK_RADIUS_X := 95.0
const TRACK_RADIUS_Z := 62.0
const ROAD_WIDTH := 15.0
const TOTAL_LAPS := 3
const CHECKPOINT_COUNT := 8
const CHECKPOINT_REWARD := 25
const LAP_REWARD := 100
const FINISH_REWARD := 250
const ENGINE_UPGRADE_COST := 150
const BRAKE_UPGRADE_COST := 120
const VEHICLE_NAMES := ["Street", "Sport", "Rally"]
const VEHICLE_COLORS := [Color(0.88, 0.08, 0.06), Color(0.08, 0.32, 0.92), Color(0.95, 0.72, 0.08)]

var car: CharacterBody3D
var camera: Camera3D
var hud_label: Label
var speed_label: Label
var garage_panel: Panel
var garage_info: Label
var car_body_material: StandardMaterial3D
var selected_vehicle := 0
var engine_level := 0
var brake_level := 0
var max_speed := 48.0
var acceleration_power := 25.0
var next_checkpoint := 1
var lap := 1
var race_time := 0.0
var race_finished := false
var coins := 0
var touch := {"accelerate": false, "brake": false, "left": false, "right": false}
var track_points: Array[Vector3] = []
var checkpoint_positions: Array[Vector3] = []

func _ready() -> void:
	_load_progress()
	_build_environment()
	_build_track()
	_build_car()
	_build_camera()
	_build_hud()

func _process(delta: float) -> void:
	if camera != null and car != null:
		var follow_pos := car.global_position + car.global_transform.basis.z * 11.0 + Vector3(0, 6.0, 0)
		camera.global_position = camera.global_position.lerp(follow_pos, minf(delta * 4.0, 1.0))
		camera.look_at(car.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	if not race_finished:
		race_time += delta
		_check_checkpoint()
	_update_hud()

func _physics_process(delta: float) -> void:
	if car == null or race_finished or (garage_panel != null and garage_panel.visible):
		return
	var accelerating := Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or touch.accelerate
	var braking := Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or touch.brake
	var steer := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or touch.left:
		steer -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or touch.right:
		steer += 1.0

	var forward := -car.global_transform.basis.z
	var signed_speed := car.velocity.dot(forward)
	if accelerating:
		signed_speed = move_toward(signed_speed, max_speed, acceleration_power * delta)
	elif braking:
		signed_speed = move_toward(signed_speed, -12.0, (32.0 + float(brake_level) * 5.0) * delta)
	else:
		signed_speed = move_toward(signed_speed, 0.0, 5.5 * delta)

	var steer_factor := clampf(absf(signed_speed) / 12.0, 0.0, 1.0)
	car.rotate_y(-steer * 1.65 * steer_factor * delta * signf(signed_speed if absf(signed_speed) > 0.1 else 1.0))
	forward = -car.global_transform.basis.z
	var desired := forward * signed_speed
	car.velocity.x = move_toward(car.velocity.x, desired.x, 18.0 * delta)
	car.velocity.z = move_toward(car.velocity.z, desired.z, 18.0 * delta)
	car.velocity.y -= 24.0 * delta
	car.move_and_slide()
	if car.global_position.y < -5.0:
		car.global_position = track_points[0] + Vector3(0, 1, 0)
		car.look_at(track_points[1], Vector3.UP)
		car.velocity = Vector3.ZERO

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.88)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(500, 400)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.34, 0.16)
	ground.material_override = mat
	ground.position.y = -0.35
	add_child(ground)

func _build_track() -> void:
	for i in range(TRACK_POINTS):
		var a := TAU * float(i) / float(TRACK_POINTS)
		var x := cos(a) * TRACK_RADIUS_X + cos(3.0 * a) * 11.0 + sin(5.0 * a) * 4.0
		var z := sin(a) * TRACK_RADIUS_Z + sin(3.0 * a) * 8.0 + cos(4.0 * a) * 3.0
		track_points.append(Vector3(x, 0.0, z))

	for i in range(TRACK_POINTS):
		var a: Vector3 = track_points[i]
		var b: Vector3 = track_points[(i + 1) % TRACK_POINTS]
		var direction := (b - a).normalized()
		var length := a.distance_to(b) + 1.2
		var center := (a + b) * 0.5
		var segment := Node3D.new()
		segment.position = center
		segment.look_at(center + direction, Vector3.UP)
		add_child(segment)

		var road := MeshInstance3D.new()
		var road_mesh := BoxMesh.new()
		road_mesh.size = Vector3(ROAD_WIDTH, 0.35, length)
		road.mesh = road_mesh
		var road_mat := StandardMaterial3D.new()
		road_mat.albedo_color = Color(0.12, 0.13, 0.15)
		road.material_override = road_mat
		segment.add_child(road)

		var road_body := StaticBody3D.new()
		var road_collision := CollisionShape3D.new()
		var road_shape := BoxShape3D.new()
		road_shape.size = Vector3(ROAD_WIDTH, 0.4, length)
		road_collision.shape = road_shape
		road_body.add_child(road_collision)
		segment.add_child(road_body)

		for side in [-1.0, 1.0]:
			var curb := MeshInstance3D.new()
			var curb_mesh := BoxMesh.new()
			curb_mesh.size = Vector3(0.9, 0.16, length * 0.48)
			curb.mesh = curb_mesh
			var curb_mat := StandardMaterial3D.new()
			curb_mat.albedo_color = Color(0.88, 0.08, 0.06) if i % 2 == 0 else Color(0.92, 0.92, 0.88)
			curb.material_override = curb_mat
			curb.position = Vector3(side * (ROAD_WIDTH * 0.5 + 0.48), 0.13, 0)
			segment.add_child(curb)

			var barrier := MeshInstance3D.new()
			var barrier_mesh := BoxMesh.new()
			barrier_mesh.size = Vector3(0.65, 1.0, length)
			barrier.mesh = barrier_mesh
			var barrier_mat := StandardMaterial3D.new()
			barrier_mat.albedo_color = Color(0.82, 0.84, 0.86)
			barrier.material_override = barrier_mat
			barrier.position = Vector3(side * (ROAD_WIDTH * 0.5 + 1.45), 0.55, 0)
			segment.add_child(barrier)

			var barrier_body := StaticBody3D.new()
			var barrier_collision := CollisionShape3D.new()
			var barrier_shape := BoxShape3D.new()
			barrier_shape.size = Vector3(0.65, 1.0, length)
			barrier_collision.shape = barrier_shape
			barrier_body.add_child(barrier_collision)
			barrier_body.position = barrier.position
			segment.add_child(barrier_body)

		if i % 12 == 0:
			_add_track_light(segment, 1.0)

	for i in range(CHECKPOINT_COUNT):
		var idx := int(float(i) * float(TRACK_POINTS) / float(CHECKPOINT_COUNT))
		checkpoint_positions.append(track_points[idx] + Vector3(0, 0.5, 0))
		var tangent := track_points[(idx + 1) % TRACK_POINTS] - track_points[idx]
		_add_checkpoint_marker(checkpoint_positions[i], i == 0, tangent)

func _add_track_light(segment: Node3D, side: float) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.12
	pole_mesh.bottom_radius = 0.18
	pole_mesh.height = 7.0
	pole.mesh = pole_mesh
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.22, 0.24, 0.27)
	pole.material_override = pole_mat
	pole.position = Vector3(side * (ROAD_WIDTH * 0.5 + 5.0), 3.5, 0)
	segment.add_child(pole)

	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(2.0, 0.12, 0.12)
	arm.mesh = arm_mesh
	arm.material_override = pole_mat
	arm.position = pole.position + Vector3(-side * 0.85, 3.25, 0)
	segment.add_child(arm)

	var lamp := OmniLight3D.new()
	lamp.position = pole.position + Vector3(-side * 1.6, 3.0, 0)
	lamp.light_color = Color(1.0, 0.88, 0.68)
	lamp.light_energy = 0.65
	lamp.omni_range = 28.0
	lamp.shadow_enabled = false
	segment.add_child(lamp)

func _add_checkpoint_marker(pos: Vector3, is_start: bool, direction: Vector3) -> void:
	var marker := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(ROAD_WIDTH, 0.12, 0.7)
	marker.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.8, 0.08) if is_start else Color(0.1, 0.75, 0.95)
	marker.material_override = mat
	marker.position = pos + Vector3(0, 0.22, 0)
	add_child(marker)
	marker.look_at(marker.position + direction, Vector3.UP)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.position = track_points[0] + Vector3(0, 0.9, 0)
	car.look_at(car.global_position + (track_points[1] - track_points[0]), Vector3.UP)
	add_child(car)

	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.0, 4.0)
	shape_node.shape = shape
	car.add_child(shape_node)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.75, 4.0)
	body.mesh = body_mesh
	car_body_material = StandardMaterial3D.new()
	car_body_material.albedo_color = VEHICLE_COLORS[selected_vehicle]
	car_body_material.metallic = 0.35
	car_body_material.roughness = 0.28
	body.material_override = car_body_material
	body.position.y = 0.05
	car.add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.65, 1.8)
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.16, 0.22)
	glass.metallic = 0.2
	cabin.material_override = glass
	cabin.position = Vector3(0, 0.68, 0.15)
	car.add_child(cabin)

	for x in [-1.05, 1.05]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.42
			wheel_mesh.bottom_radius = 0.42
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(x, -0.28, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.025, 0.03)
			wheel.material_override = rubber
			car.add_child(wheel)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 75.0
	add_child(camera)
	camera.global_position = car.global_position + Vector3(0, 6, 11)
	camera.look_at(car.global_position, Vector3.UP)

func _check_checkpoint() -> void:
	if checkpoint_positions.is_empty() or next_checkpoint >= checkpoint_positions.size():
		return
	if car.global_position.distance_to(checkpoint_positions[next_checkpoint]) < 10.0:
		coins += CHECKPOINT_REWARD
		_save_progress()
		next_checkpoint += 1
		if next_checkpoint >= CHECKPOINT_COUNT:
			next_checkpoint = 0
			lap += 1
			if lap <= TOTAL_LAPS:
				coins += LAP_REWARD
				_save_progress()
			if lap > TOTAL_LAPS:
				race_finished = true
				lap = TOTAL_LAPS
				coins += FINISH_REWARD
				_save_progress()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.03, 0.04, 0.65)
	panel.position = Vector2(18, 18)
	panel.size = Vector2(360, 112)
	layer.add_child(panel)

	hud_label = Label.new()
	hud_label.position = Vector2(16, 10)
	hud_label.add_theme_font_size_override("font_size", 20)
	panel.add_child(hud_label)

	speed_label = Label.new()
	speed_label.position = Vector2(16, 72)
	speed_label.add_theme_font_size_override("font_size", 20)
	panel.add_child(speed_label)

	_add_touch_button(layer, "◀", Vector2(35, -125), "left")
	_add_touch_button(layer, "▶", Vector2(155, -125), "right")
	_add_touch_button(layer, "FREIO", Vector2(-240, -125), "brake")
	_add_touch_button(layer, "ACELERAR", Vector2(-115, -125), "accelerate")
	_build_garage(layer)

func _build_garage(layer: CanvasLayer) -> void:
	var open_button := Button.new()
	open_button.text = "GARAGEM"
	open_button.anchor_left = 1.0
	open_button.anchor_right = 1.0
	open_button.anchor_top = 0.0
	open_button.anchor_bottom = 0.0
	open_button.position = Vector2(-180, 22)
	open_button.custom_minimum_size = Vector2(150, 52)
	open_button.add_theme_font_size_override("font_size", 20)
	layer.add_child(open_button)
	open_button.pressed.connect(_toggle_garage)

	garage_panel = Panel.new()
	garage_panel.position = Vector2(350, 135)
	garage_panel.size = Vector2(580, 450)
	garage_panel.visible = false
	layer.add_child(garage_panel)

	var title := Label.new()
	title.text = "GARAGEM E MELHORIAS"
	title.position = Vector2(24, 16)
	title.add_theme_font_size_override("font_size", 28)
	garage_panel.add_child(title)

	garage_info = Label.new()
	garage_info.position = Vector2(24, 62)
	garage_info.size = Vector2(530, 70)
	garage_info.add_theme_font_size_override("font_size", 19)
	garage_panel.add_child(garage_info)

	var car_title := Label.new()
	car_title.text = "SELECIONE SEU CARRO"
	car_title.position = Vector2(24, 145)
	car_title.add_theme_font_size_override("font_size", 18)
	garage_panel.add_child(car_title)

	for i in range(VEHICLE_NAMES.size()):
		var vehicle_button := Button.new()
		vehicle_button.text = VEHICLE_NAMES[i]
		vehicle_button.position = Vector2(24 + i * 175, 180)
		vehicle_button.size = Vector2(155, 54)
		garage_panel.add_child(vehicle_button)
		vehicle_button.pressed.connect(_select_vehicle.bind(i))

	var engine_button := Button.new()
	engine_button.text = "MELHORAR MOTOR"
	engine_button.position = Vector2(24, 270)
	engine_button.size = Vector2(245, 62)
	garage_panel.add_child(engine_button)
	engine_button.pressed.connect(_buy_engine_upgrade)

	var brake_button := Button.new()
	brake_button.text = "MELHORAR FREIOS"
	brake_button.position = Vector2(300, 270)
	brake_button.size = Vector2(245, 62)
	garage_panel.add_child(brake_button)
	brake_button.pressed.connect(_buy_brake_upgrade)

	var close_button := Button.new()
	close_button.text = "VOLTAR À CORRIDA"
	close_button.position = Vector2(150, 365)
	close_button.size = Vector2(280, 58)
	garage_panel.add_child(close_button)
	close_button.pressed.connect(_toggle_garage)

	_refresh_garage()

func _toggle_garage() -> void:
	garage_panel.visible = not garage_panel.visible
	if garage_panel.visible:
		_refresh_garage()
	if car != null:
		car.set_physics_process(not garage_panel.visible)

func _select_vehicle(index: int) -> void:
	selected_vehicle = clampi(index, 0, VEHICLE_NAMES.size() - 1)
	if car_body_material != null:
		car_body_material.albedo_color = VEHICLE_COLORS[selected_vehicle]
	_save_progress()
	_refresh_garage()

func _buy_engine_upgrade() -> void:
	if engine_level >= 5 or coins < ENGINE_UPGRADE_COST:
		return
	coins -= ENGINE_UPGRADE_COST
	engine_level += 1
	max_speed += 4.0
	acceleration_power += 2.0
	_save_progress()
	_refresh_garage()

func _buy_brake_upgrade() -> void:
	if brake_level >= 5 or coins < BRAKE_UPGRADE_COST:
		return
	coins -= BRAKE_UPGRADE_COST
	brake_level += 1
	_save_progress()
	_refresh_garage()

func _refresh_garage() -> void:
	if garage_info == null:
		return
	garage_info.text = "Créditos: %d\nCarro: %s | Motor: %d/5 | Freios: %d/5\nVelocidade máxima: %d km/h" % [coins, VEHICLE_NAMES[selected_vehicle], engine_level, brake_level, int(max_speed * 3.6)]

func _save_progress() -> void:
	var save := ConfigFile.new()
	save.set_value("garage", "coins", coins)
	save.set_value("garage", "vehicle", selected_vehicle)
	save.set_value("garage", "engine_level", engine_level)
	save.set_value("garage", "brake_level", brake_level)
	save.save("user://moraes_driving.cfg")

func _load_progress() -> void:
	var save := ConfigFile.new()
	if save.load("user://moraes_driving.cfg") != OK:
		return
	coins = int(save.get_value("garage", "coins", 0))
	selected_vehicle = clampi(int(save.get_value("garage", "vehicle", 0)), 0, VEHICLE_NAMES.size() - 1)
	engine_level = clampi(int(save.get_value("garage", "engine_level", 0)), 0, 5)
	brake_level = clampi(int(save.get_value("garage", "brake_level", 0)), 0, 5)
	max_speed = 48.0 + engine_level * 4.0
	acceleration_power = 25.0 + engine_level * 2.0

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(105, 78)
	button.anchor_left = 0.0 if offset.x >= 0 else 1.0
	button.anchor_right = 0.0 if offset.x >= 0 else 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 20)
	layer.add_child(button)
	button.button_down.connect(func(): touch[action] = true)
	button.button_up.connect(func(): touch[action] = false)

func _update_hud() -> void:
	if hud_label == null or speed_label == null or car == null:
		return
	var status := "CORRIDA CONCLUÍDA!" if race_finished else "Volta: %d / %d   CP: %d / %d" % [lap, TOTAL_LAPS, next_checkpoint + 1, CHECKPOINT_COUNT]
	hud_label.text = "MORAES DRIVING\n" + status + "\nCréditos: %d" % coins
	var kmh := int(Vector2(car.velocity.x, car.velocity.z).length() * 3.6)
	speed_label.text = "%d km/h     Tempo: %02d:%05.2f" % [kmh, int(race_time / 60.0), fmod(race_time, 60.0)]
