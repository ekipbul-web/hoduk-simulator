extends StaticBody3D

@export var npc_name := "Mahalleli"
@export_multiline var dialogue := "Selam komşu!"

func _ready() -> void:
	add_to_group("npc")
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.36
	capsule_shape.height = 1.82
	collision.shape = capsule_shape
	collision.position.y = 0.91
	add_child(collision)
	var outfit := _npc_color()
	_part(BoxMesh.new(), Vector3(0, 1.12, 0), Vector3(0.72, 0.82, 0.38), outfit)
	_part(BoxMesh.new(), Vector3(0, 0.53, 0), Vector3(0.58, 0.76, 0.34), Color(0.16, 0.17, 0.19))
	_part(BoxMesh.new(), Vector3(-0.17, 0.22, 0), Vector3(0.23, 0.42, 0.31), Color(0.09, 0.10, 0.12))
	_part(BoxMesh.new(), Vector3(0.17, 0.22, 0), Vector3(0.23, 0.42, 0.31), Color(0.09, 0.10, 0.12))
	_part(BoxMesh.new(), Vector3(-0.17, 0.08, -0.09), Vector3(0.28, 0.15, 0.48), Color(0.025, 0.03, 0.04))
	_part(BoxMesh.new(), Vector3(0.17, 0.08, -0.09), Vector3(0.28, 0.15, 0.48), Color(0.025, 0.03, 0.04))
	_part(CylinderMesh.new(), Vector3(0, 1.58, 0), Vector3(0.14, 0.20, 0.14), Color(0.62, 0.39, 0.27))
	_part(SphereMesh.new(), Vector3(0, 1.82, 0), Vector3(0.48, 0.56, 0.43), Color(0.70, 0.48, 0.34))
	_part(SphereMesh.new(), Vector3(0, 2.02, 0.01), Vector3(0.49, 0.23, 0.45), Color(0.04, 0.03, 0.025))
	_part(BoxMesh.new(), Vector3(-0.39, 1.13, 0), Vector3(0.22, 0.68, 0.25), outfit)
	_part(BoxMesh.new(), Vector3(0.39, 1.13, 0), Vector3(0.22, 0.68, 0.25), outfit)
	_part(SphereMesh.new(), Vector3(-0.39, 0.78, 0), Vector3(0.14, 0.16, 0.14), Color(0.70, 0.48, 0.34))
	_part(SphereMesh.new(), Vector3(0.39, 0.78, 0), Vector3(0.14, 0.16, 0.14), Color(0.70, 0.48, 0.34))
	var label := Label3D.new()
	label.text = npc_name
	label.position.y = 2.42
	label.font_size = 36
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.94, 0.78)
	add_child(label)

func _part(mesh_resource: Resource, pos: Vector3, dimensions: Vector3, color: Color) -> void:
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
	if not (mesh_resource is BoxMesh):
		mesh_instance.scale = dimensions
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	mesh_instance.material_override = material
	add_child(mesh_instance)

func _npc_color() -> Color:
	var colors := [
		Color(0.16, 0.38, 0.24),
		Color(0.65, 0.18, 0.14),
		Color(0.15, 0.22, 0.42),
		Color(0.42, 0.22, 0.48),
		Color(0.55, 0.39, 0.16)
	]
	return colors[abs(hash(npc_name)) % colors.size()]

func interact() -> String:
	return npc_name + ": " + dialogue
