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
	var env := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)


func _build_world() -> void:
	# Suelo grande
	add_child(_make_box(Vector3(400, 1, 400), Vector3(0, -0.5, 0), Color(0.35, 0.55, 0.3)))

	# Cajas de referencia repartidas al azar
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in 40:
		var s := Vector3(rng.randf_range(1.5, 5.0), rng.randf_range(1.0, 4.0), rng.randf_range(1.5, 5.0))
		var p := Vector3(rng.randf_range(-60, 60), s.y * 0.5, rng.randf_range(-60, 60))
		if p.length() < 6.0:
			continue
		var c := Color(rng.randf_range(0.4, 0.8), rng.randf_range(0.4, 0.8), rng.randf_range(0.4, 0.8))
		add_child(_make_box(s, p, c))


func _make_box(size: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	box.material = mat
	mesh.mesh = box

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape

	body.add_child(mesh)
	body.add_child(col)
	body.position = pos
	return body
