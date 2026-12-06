extends CharacterBody3D
# Equivale a PlayerMotor + CameraModeSwitcher de tu proyecto Unity.

@export var walk_speed := 4.2
@export var run_speed := 6.5
@export var jump_height := 1.1
@export var gravity := 22.0
@export var look_sensitivity := 0.005

var touch = null  # lo asigna main.gd (controles táctiles)

var first_person := false
var yaw := 0.0
var pitch := -0.25
var jump_requested := false

var visual: Node3D
var pivot: Node3D
var cam: Camera3D

const THIRD_PERSON_OFFSET := Vector3(0.5, 0.3, 3.2)


func _ready() -> void:
	# Colisión
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.8
	col.shape = shape
	col.position = Vector3(0, 0.9, 0)
	add_child(col)

	# Cuerpo visible (cápsula + "arma" para ver hacia dónde mira)
	visual = Node3D.new()
	add_child(visual)

	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.2, 0.35, 0.8)
	capsule.material = body_mat
	body.mesh = capsule
	body.position = Vector3(0, 0.9, 0)
	visual.add_child(body)

	var gun := MeshInstance3D.new()
	var gun_mesh := BoxMesh.new()
	gun_mesh.size = Vector3(0.12, 0.12, 0.7)
	var gun_mat := StandardMaterial3D.new()
	gun_mat.albedo_color = Color(0.1, 0.1, 0.1)
	gun_mesh.material = gun_mat
	gun.mesh = gun_mesh
	gun.position = Vector3(0.3, 1.2, -0.5)
	visual.add_child(gun)

	# Cámara: el pivote no hereda la rotación del cuerpo
	pivot = Node3D.new()
	pivot.top_level = true
	add_child(pivot)

	cam = Camera3D.new()
	cam.position = THIRD_PERSON_OFFSET
	cam.current = true
	pivot.add_child(cam)


func request_jump() -> void:
	jump_requested = true


func toggle_camera() -> void:
	first_person = not first_person
	cam.position = Vector3.ZERO if first_person else THIRD_PERSON_OFFSET
	visual.visible = not first_person


func _input(event: InputEvent) -> void:
	# Atajos de teclado para probar en PC
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			request_jump()
		elif event.keycode == KEY_C:
			toggle_camera()


func _keyboard_vector() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W): v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): v.y += 1.0
	if Input.is_physical_key_pressed(KEY_A): v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): v.x += 1.0
	return v


func _physics_process(delta: float) -> void:
	# Cámara: arrastrar con el dedo en la mitad derecha
	if touch != null:
		var look: Vector2 = touch.consume_look()
		yaw -= look.x * look_sensitivity
		pitch = clamp(pitch - look.y * look_sensitivity, -1.2, 1.0)

	# Movimiento: joystick + teclado
	var move := _keyboard_vector()
	var sprinting := Input.is_physical_key_pressed(KEY_SHIFT)
	if touch != null:
		move += touch.move_vector
		sprinting = sprinting or touch.sprinting
	move = move.limit_length(1.0)

	var dir := Basis(Vector3.UP, yaw) * Vector3(move.x, 0.0, move.y)
	var speed := run_speed if sprinting else walk_speed
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

	# Salto y gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump_requested:
		velocity.y = sqrt(2.0 * gravity * jump_height)
	jump_requested = false

	move_and_slide()

	# El cuerpo gira hacia donde camina (como en tu PlayerMotor)
	if dir.length_squared() > 0.01:
		var target := atan2(-dir.x, -dir.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target, 12.0 * delta)


func _process(_delta: float) -> void:
	pivot.global_position = global_position + Vector3(0, 1.6, 0)
	pivot.rotation = Vector3(pitch, yaw, 0)
