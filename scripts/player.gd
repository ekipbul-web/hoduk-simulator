extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 8.0
const TURN_SPEED := 10.0
const LOOK_SENSITIVITY := 0.004

var camera_pivot: Node3D
var camera: Camera3D
var controls: Control
var camera_yaw := 0.0
var camera_pitch := -0.22

func _ready() -> void:
	_build_character()
	_build_camera()
	controls = get_tree().get_first_node_in_group("mobile_controls")

func _build_character() -> void:
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.4
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.9
	add_child(collision)

	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.4
	body_mesh.height = 1.8
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.09, 0.12, 0.16)
	body_material.roughness = 0.9
	body_mesh.material = body_material
	body.mesh = body_mesh
	body.position.y = 0.9
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.72, 0.51, 0.37)
	head_mesh.material = skin
	head.mesh = head_mesh
	head.position = Vector3(0, 1.82, 0)
	add_child(head)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.26
	hair_mesh.height = 0.22
	var hair_material := StandardMaterial3D.new()
	hair_material.albedo_color = Color(0.055, 0.045, 0.04)
	hair_mesh.material = hair_material
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 2.0, 0)
	add_child(hair)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.top_level = true
	camera_pivot.global_position = global_position + Vector3(0, 1.45, 0)
	add_child(camera_pivot)

	var arm := SpringArm3D.new()
	arm.spring_length = 5.2
	arm.margin = 0.25
	arm.rotation = Vector3(camera_pitch, 0, 0)
	camera_pivot.add_child(arm)

	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	camera.current = true
	arm.add_child(camera)

func _physics_process(delta: float) -> void:
	if controls == null or not is_instance_valid(controls):
		controls = get_tree().get_first_node_in_group("mobile_controls")

	var input_vector := Vector2.ZERO
	var sprinting := false
	if controls != null:
		input_vector = controls.move_vector
		sprinting = controls.is_sprinting
		camera_yaw -= controls.camera_delta.x * LOOK_SENSITIVITY
		camera_pitch = clamp(camera_pitch - controls.camera_delta.y * LOOK_SENSITIVITY, -0.75, 0.12)
		controls.camera_delta = Vector2.ZERO
	else:
		input_vector = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		sprinting = Input.is_key_pressed(KEY_SHIFT)
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			var mouse_delta := Input.get_last_mouse_velocity() * delta
			camera_yaw -= mouse_delta.x * LOOK_SENSITIVITY
			camera_pitch = clamp(camera_pitch - mouse_delta.y * LOOK_SENSITIVITY, -0.75, 0.12)

	camera_pivot.global_position = global_position + Vector3(0, 1.45, 0)
	camera_pivot.rotation.y = camera_yaw
	var spring := camera_pivot.get_child(0) as SpringArm3D
	spring.rotation.x = camera_pitch

	var forward := -camera_pivot.global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()
	var right := camera_pivot.global_transform.basis.x
	right.y = 0
	right = right.normalized()
	var direction := (right * input_vector.x + forward * -input_vector.y).normalized()

	var speed := RUN_SPEED if sprinting else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.5
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = 6.0

	if direction.length() > 0.08:
		var target_rotation := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, TURN_SPEED * delta)
	move_and_slide()
