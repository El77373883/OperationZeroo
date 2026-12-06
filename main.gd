extends Node3D

const PlayerScript := preload("res://player.gd")
const TouchScript := preload("res://touch_controls.gd")


func _ready() -> void:
	_build_environment()
	_build_world()

	var hud := CanvasLayer.new()
	add_child(hud)

	var touch := TouchScript.new()
	hud.add_child(touch)

	var player := PlayerScript.new()
	player.touch = touch
	player.position = Vector3(0, 1.0, 0)
	add_child(player)

	touch.jump_pressed.connect(player.request_jump)
	touch.camera_toggled.connect(player.toggle_camera)

	var label := Label.new()
	label.text = "OPERATION ZERO - prototipo"
	label.position = Vector2(20, 12)
	hud.add_child(label)


func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.45, 0.85)
	sky_mat.sky_horizon_color = Color(0.78, 0.86, 0.95)
	sky_mat.ground_horizon_color = Color(0.78, 0.86, 0.95)
	sky_mat.ground_bottom_color = Color(0.45, 0.55, 0.4)

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.78, 0.86, 0.95)
	env.fog_density = 0.006
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.05

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)


func _build_world() -> void:
	# Suelo grande de cesped
	add_child(_make_box(Vector3(600, 1, 600), Vector3(0, -0.5, 0), Color(0.36, 0.58, 0.28)))

	var rng := RandomNumberGenerator.new()
	rng.seed = 12345

	# Arboles
	var trees := 0
	while trees < 140:
		var p := Vector3(rng.randf_range(-130, 130), 0, rng.randf_range(-130, 130))
		if p.length() < 10.0:
			continue
		_add_tree(p, rng)
		trees += 1

	# Rocas
	var rocks := 0
	while rocks < 40:
		var p := Vector3(rng.randf_range(-120, 120), 0, rng.randf_range(-120, 120))
		if p.length() < 8.0:
			continue
		var s := rng.randf_range(0.8, 2.2)
		var g := rng.randf_range(0.45, 0.6)
		var rock := _make_box(Vector3(s * 1.3, s, s * 1.1), Vector3(p.x, s * 0.4, p.z), Color(g, g, g * 1.05))
		rock.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0, TAU), rng.randf_range(-0.2, 0.2))
		add_child(rock)
		rocks += 1

	# Casas
	var spots := [
		Vector3(25, 0, 10), Vector3(-30, 0, 20), Vector3(40, 0, -30), Vector3(-45, 0, -35),
		Vector3(10, 0, 55), Vector3(-15, 0, -60), Vector3(70, 0, 30), Vector3(-75, 0, 5),
	]
	for sp in spots:
		_add_house(sp, rng.randf_range(0, TAU))

	# Algunas cajas de suministros de madera
	for i in 15:
		var p := Vector3(rng.randf_range(-50, 50), 0.5, rng.randf_range(-50, 50))
		if p.length() < 6.0:
			continue
		add_child(_make_box(Vector3(1, 1, 1), p, Color(0.55, 0.38, 0.2)))


func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	return m


func _make_box(size: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = _mat(color)
	mesh.mesh = box

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape

	body.add_child(mesh)
	body.add_child(col)
	body.position = pos
	return body


func _add_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var s := rng.randf_range(0.8, 1.6)
	var body := StaticBody3D.new()
	body.position = pos

	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.18 * s
	tm.bottom_radius = 0.26 * s
	tm.height = 2.0 * s
	tm.radial_segments = 6
	tm.rings = 1
	tm.material = _mat(Color(0.4, 0.27, 0.15))
	trunk.mesh = tm
	trunk.position.y = 1.0 * s
	body.add_child(trunk)

	var green := Color(0.14, rng.randf_range(0.42, 0.6), 0.2)
	var c1 := MeshInstance3D.new()
	var m1 := CylinderMesh.new()
	m1.top_radius = 0.0
	m1.bottom_radius = 1.5 * s
	m1.height = 2.4 * s
	m1.radial_segments = 7
	m1.rings = 1
	m1.material = _mat(green)
	c1.mesh = m1
	c1.position.y = 2.9 * s
	body.add_child(c1)

	var c2 := MeshInstance3D.new()
	var m2 := CylinderMesh.new()
	m2.top_radius = 0.0
	m2.bottom_radius = 1.05 * s
	m2.height = 2.0 * s
	m2.radial_segments = 7
	m2.rings = 1
	m2.material = _mat(green.lightened(0.1))
	c2.mesh = m2
	c2.position.y = 4.2 * s
	body.add_child(c2)

	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.3 * s
	shape.height = 2.0 * s
	col.shape = shape
	col.position.y = 1.0 * s
	body.add_child(col)

	add_child(body)


func _add_house(pos: Vector3, rot_y: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	root.add_child(_make_box(Vector3(6, 3, 5), Vector3(0, 1.5, 0), Color(0.86, 0.8, 0.68)))

	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(6.6, 1.6, 5.6)
	pm.material = _mat(Color(0.65, 0.22, 0.18))
	roof.mesh = pm
	roof.position = Vector3(0, 3.8, 0)
	root.add_child(roof)

	add_child(root)
