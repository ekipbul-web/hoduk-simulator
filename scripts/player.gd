extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 8.0
const TURN_SPEED := 10.0
const LOOK_SENSITIVITY := 0.004

var camera_pivot: Node3D
var camera: Camera3D
var controls
var camera_yaw := 0.0
var camera_pitch := -0.22
var current_npc: StaticBody3D
var dialog_label: Label
var world_controller: Node
var dialog_time := 0.0

func _ready() -> void:
	_build_character()
	_build_camera()
	_build_interaction_area()
	controls = get_tree().get_first_node_in_group("mobile_controls")

func _build_character() -> void:
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.36
	capsule_shape.height = 1.82
	collision.shape = capsule_shape
	collision.position.y = 0.91
	add_child(collision)

	# A readable low-poly human silhouette: jacket, trousers, shoes, neck,
	# head, ears, hair and facial details instead of one capsule primitive.
	_add_part(BoxMesh.new(), Vector3(0, 1.12, 0), Vector3(0.72, 0.82, 0.38), Color(0.10, 0.16, 0.24))
	_add_part(BoxMesh.new(), Vector3(0, 0.53, 0), Vector3(0.58, 0.76, 0.34), Color(0.12, 0.14, 0.18))
	_add_part(BoxMesh.new(), Vector3(-0.17, 0.22, 0.02), Vector3(0.23, 0.42, 0.31), Color(0.08, 0.10, 0.13))
	_add_part(BoxMesh.new(), Vector3(0.17, 0.22, 0.02), Vector3(0.23, 0.42, 0.31), Color(0.08, 0.10, 0.13))
	_add_part(BoxMesh.new(), Vector3(-0.17, 0.08, -0.09), Vector3(0.28, 0.15, 0.48), Color(0.025, 0.03, 0.04))
	_add_part(BoxMesh.new(), Vector3(0.17, 0.08, -0.09), Vector3(0.28, 0.15, 0.48), Color(0.025, 0.03, 0.04))
	_add_part(CylinderMesh.new(), Vector3(0, 1.58, 0), Vector3(0.14, 0.20, 0.14), Color(0.62, 0.39, 0.27))
	_add_part(SphereMesh.new(), Vector3(0, 1.82, 0), Vector3(0.48, 0.56, 0.43), Color(0.70, 0.48, 0.34))
	_add_part(SphereMesh.new(), Vector3(0, 2.02, 0.01), Vector3(0.49, 0.23, 0.45), Color(0.035, 0.03, 0.028))
	_add_part(BoxMesh.new(), Vector3(-0.39, 1.13, 0), Vector3(0.22, 0.68, 0.25), Color(0.10, 0.16, 0.24))
	_add_part(BoxMesh.new(), Vector3(0.39, 1.13, 0), Vector3(0.22, 0.68, 0.25), Color(0.10, 0.16, 0.24))
	_add_part(SphereMesh.new(), Vector3(-0.39, 0.78, 0), Vector3(0.14, 0.16, 0.14), Color(0.70, 0.48, 0.34))
	_add_part(SphereMesh.new(), Vector3(0.39, 0.78, 0), Vector3(0.14, 0.16, 0.14), Color(0.70, 0.48, 0.34))
	_add_part(SphereMesh.new(), Vector3(-0.10, 1.84, -0.205), Vector3(0.045, 0.055, 0.025), Color(0.035, 0.025, 0.02))
	_add_part(SphereMesh.new(), Vector3(0.10, 1.84, -0.205), Vector3(0.045, 0.055, 0.025), Color(0.035, 0.025, 0.02))

func _add_part(mesh_resource: Resource, pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	if mesh_resource is BoxMesh:
		(mesh_resource as BoxMesh).size = dimensions
	elif mesh_resource is SphereMesh:
		(mesh_resource as SphereMesh).radius = 0.5
		(mesh_resource as SphereMesh).height = 1.0
	elif mesh_resource is CylinderMesh:
		(mesh_resource as CylinderMesh).top_radius = 0.5
		(mesh_resource as CylinderMesh).bottom_radius = 0.5
		(mesh_resource as CylinderMesh).height = 1.0
	mesh_instance.mesh = mesh_resource
	mesh_instance.position = pos
	mesh_instance.scale = dimensions if not (mesh_resource is BoxMesh) else Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.78
	mesh_instance.material_override = mat
	add_child(mesh_instance)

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
	camera.current = true
	arm.add_child(camera)

func _build_interaction_area() -> void:
	var area := Area3D.new()
	area.name = "NPCDetection"
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitoring = true
	var shape_node := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 3.4
	shape_node.shape = sphere
	shape_node.position.y = 0.9
	area.add_child(shape_node)
	area.body_entered.connect(_on_interaction_body_entered)
	area.body_exited.connect(_on_interaction_body_exited)
	add_child(area)

func _on_interaction_body_entered(body: Node3D) -> void:
	if body.is_in_group("npc"):
		current_npc = body as StaticBody3D

func _on_interaction_body_exited(body: Node3D) -> void:
	if body == current_npc:
		current_npc = null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_interact()

func _interact() -> void:
	if current_npc == null or not is_instance_valid(current_npc):
		if dialog_label:
			dialog_label.text = "Yakında konuşabileceğin biri yok."
			dialog_time = 2.0
		return
	if dialog_label and current_npc.has_method("interact"):
		if world_controller != null and world_controller.has_method("handle_npc_interaction"):
			dialog_label.text = world_controller.handle_npc_interaction(current_npc)
		else:
			dialog_label.text = current_npc.interact()
		dialog_time = 5.0

func _physics_process(delta: float) -> void:
	if dialog_time > 0.0:
		dialog_time -= delta
		if dialog_time <= 0.0 and dialog_label:
			dialog_label.text = ""
	if controls == null or not is_instance_valid(controls):
		controls = get_tree().get_first_node_in_group("mobile_controls")
	var input_vector := Vector2.ZERO
	var sprinting := false
	if controls != null:
		input_vector = controls.get("move_vector")
		sprinting = bool(controls.get("is_sprinting"))
		var look_delta: Vector2 = controls.get("camera_delta")
		camera_yaw -= look_delta.x * LOOK_SENSITIVITY
		camera_pitch = clamp(camera_pitch - look_delta.y * LOOK_SENSITIVITY, -0.75, 0.12)
		controls.set("camera_delta", Vector2.ZERO)
		if bool(controls.get("interact_requested")):
			controls.set("interact_requested", false)
			_interact()
	else:
		input_vector = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		sprinting = Input.is_key_pressed(KEY_SHIFT)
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
