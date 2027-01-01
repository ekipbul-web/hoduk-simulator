extends StaticBody3D

@export var npc_name := "Mahalleli"
@export_multiline var dialogue := "Selam komşu!"

func _ready() -> void:
	add_to_group("npc")
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.38
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.9
	add_child(collision)

	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.38
	body_mesh.height = 1.55
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = _npc_color()
	body_mesh.material = body_material
	body.mesh = body_mesh
	body.position.y = 0.83
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.72, 0.51, 0.37)
	head_mesh.material = skin
	head.mesh = head_mesh
	head.position.y = 1.82
	add_child(head)

	var label := Label3D.new()
	label.text = npc_name
	label.position.y = 2.35
	label.font_size = 36
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.94, 0.78)
	add_child(label)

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
