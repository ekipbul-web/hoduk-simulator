extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const NPC_SCRIPT := preload("res://scripts/npc.gd")
const CONTROLS_SCRIPT := preload("res://scripts/mobile_controls.gd")

var dialog_label: Label
var money_label: Label
var mission_label: Label
var player_money := 1000
var delivery_started := false
var delivery_completed := false

func _ready() -> void:
	_setup_environment()
	_build_neighborhood()
	_spawn_people()
	_create_hud()
	_spawn_player()

func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.22, 0.43, 0.68)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.79)
	sky_material.ground_bottom_color = Color(0.19, 0.22, 0.19)
	sky_material.ground_horizon_color = Color(0.58, 0.59, 0.52)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	environment.ambient_light_energy = 0.8
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_neighborhood() -> void:
	_add_box(Vector3(0, -0.35, 0), Vector3(120, 0.6, 120), Color(0.31, 0.42, 0.28), true)
	_add_box(Vector3(0, 0.02, 0), Vector3(14, 0.12, 112), Color(0.16, 0.17, 0.17))
	_add_box(Vector3(-9.1, 0.12, 0), Vector3(4.2, 0.28, 112), Color(0.58, 0.56, 0.49))
	_add_box(Vector3(9.1, 0.12, 0), Vector3(4.2, 0.28, 112), Color(0.58, 0.56, 0.49))

	for z in range(-48, 52, 8):
		_add_box(Vector3(0, 0.095, z), Vector3(0.22, 0.025, 3.6), Color(0.91, 0.86, 0.68))

	for z in [-38, -20, 0, 20, 38]:
		_add_house(Vector3(-17, 0, z), Color(0.72, 0.48, 0.32), true)
		_add_house(Vector3(17, 0, z), Color(0.58, 0.59, 0.55), false)

	for z in [-30, -10, 12, 32]:
		_add_tree(Vector3(-11.2, 0, z))
		_add_tree(Vector3(11.2, 0, z))

	for z in [-25, 5, 35]:
		_add_lamp(Vector3(-7.2, 0, z))
		_add_lamp(Vector3(7.2, 0, z))

	_add_parked_car(Vector3(-4.5, 0, -13), Color(0.72, 0.13, 0.12))
	_add_parked_car(Vector3(4.5, 0, 26), Color(0.12, 0.32, 0.66))

	var sign := Label3D.new()
	sign.text = "HÖDÜK MAHALLESİ"
	sign.position = Vector3(0, 4.2, -48)
	sign.font_size = 72
	sign.pixel_size = 0.012
	sign.modulate = Color(1.0, 0.83, 0.27)
	add_child(sign)

func _add_house(origin: Vector3, wall_color: Color, faces_right: bool) -> void:
	_add_box(origin + Vector3(0, 2.5, 0), Vector3(8, 5, 8), wall_color, true)
	_add_box(origin + Vector3(0, 5.15, 0), Vector3(8.5, 0.35, 8.5), Color(0.28, 0.22, 0.19))
	var facade_x := 4.08 if faces_right else -4.08
	var door_x := facade_x + (0.08 if faces_right else -0.08)
	_add_box(origin + Vector3(door_x, 1.15, 0), Vector3(0.18, 2.3, 1.25), Color(0.25, 0.15, 0.1))
	for z in [-2.4, 2.2]:
		_add_box(origin + Vector3(facade_x, 3.0, z), Vector3(0.16, 1.15, 1.35), Color(0.19, 0.39, 0.48))
		_add_box(origin + Vector3(facade_x * 1.015, 3.0, z), Vector3(0.2, 0.08, 1.5), Color(0.86, 0.79, 0.62))

func _add_tree(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 2.0
	trunk_mesh.material = _material(Color(0.32, 0.2, 0.12))
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 1.0, 0)
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.25
	crown_mesh.height = 2.5
	crown_mesh.material = _material(Color(0.16, 0.38, 0.19))
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.65, 0)
	add_child(crown)

func _add_lamp(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 2.2, 0), Vector3(0.12, 4.4, 0.12), Color(0.12, 0.13, 0.13))
	_add_box(pos + Vector3(0, 4.45, 0), Vector3(0.8, 0.18, 0.3), Color(0.92, 0.82, 0.52))

func _add_parked_car(pos: Vector3, paint: Color) -> void:
	# More complete compact sedan silhouette with separate body panels,
	# glass, lights, bumpers, mirrors, wheels and metallic hubs.
	_add_box(pos + Vector3(0, 0.68, 0), Vector3(2.05, 0.72, 4.25), paint)
	_add_box(pos + Vector3(0, 1.23, -0.12), Vector3(1.78, 0.68, 2.25), Color(0.12, 0.19, 0.24))
	_add_box(pos + Vector3(0, 1.59, -0.12), Vector3(1.62, 0.08, 1.95), Color(0.10, 0.16, 0.20))
	# Front hood and rear boot create a less toy-like profile.
	_add_box(pos + Vector3(0, 1.02, -1.48), Vector3(1.94, 0.16, 1.05), paint)
	_add_box(pos + Vector3(0, 1.02, 1.62), Vector3(1.94, 0.16, 0.72), paint)
	_add_box(pos + Vector3(0, 0.36, -2.12), Vector3(1.92, 0.22, 0.12), Color(0.12, 0.12, 0.13))
	_add_box(pos + Vector3(0, 0.36, 2.12), Vector3(1.92, 0.22, 0.12), Color(0.12, 0.12, 0.13))
	for x in [-0.76, 0.76]:
		_add_box(pos + Vector3(x, 1.0, -2.02), Vector3(0.36, 0.24, 0.08), Color(0.95, 0.86, 0.62))
		_add_box(pos + Vector3(x, 0.98, 2.14), Vector3(0.34, 0.22, 0.08), Color(0.68, 0.08, 0.06))
		_add_box(pos + Vector3(x * 1.22, 1.26, -0.92), Vector3(0.24, 0.18, 0.24), paint)
	for x in [-1.02, 1.02]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.39
			wheel_mesh.bottom_radius = 0.39
			wheel_mesh.height = 0.22
			wheel_mesh.material = _material(Color(0.035, 0.04, 0.045))
			wheel.mesh = wheel_mesh
			wheel.position = pos + Vector3(x, 0.43, z)
			wheel.rotation_degrees.z = 90
			add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.19
			hub_mesh.bottom_radius = 0.19
			hub_mesh.height = 0.235
			hub_mesh.material = _material(Color(0.48, 0.50, 0.52))
			hub.mesh = hub_mesh
			hub.position = pos + Vector3(x * 1.01, 0.43, z)
			hub.rotation_degrees.z = 90
			add_child(hub)

func handle_npc_interaction(npc: Node) -> String:
	var npc_name := str(npc.get("npc_name"))
	if npc_name == "Nuri Baba":
		if delivery_completed:
			return "Nuri Baba: Sağ ol evlat, teslimat işini güzel yaptın."
		if not delivery_started:
			delivery_started = true
			mission_label.text = "GÖREV: Paketi Ece'ye teslim et"
			return "Nuri Baba: Şu paketi Ece'ye götür. Teslim edince 250 TL senin!"
		return "Nuri Baba: Paket Ece'de seni bekliyor. Hadi teslim et!"
	if npc_name == "Ece":
		if delivery_started and not delivery_completed:
			delivery_completed = true
			player_money += 250
			money_label.text = "₺ " + str(player_money)
			mission_label.text = "GÖREV TAMAMLANDI: +250 TL"
			return "Ece: Paket geldi, teşekkürler! Nuri'nin ödülünü hesabına ekledim. +250 TL"
		return "Ece: Selam! Bir teslimatın mı vardı?"
	return npc.interact()

func _spawn_people() -> void:
	var names := ["Murat Abi", "Nuri Baba", "Cemil", "Ece", "Mahalleli"]
	var lines := [
		"Mahalleye hoş geldin! Şu sokakta herkes birbirini tanır.",
		"Evlat, çalışmadan para kazanılmaz. İş ilanlarına göz at.",
		"Ben Cemil. Şimdilik motorumla paket dağıtıyorum!",
		"Selam! Mahallede yeni misin? Etrafı keşfet.",
		"Bugün mahallede hava güzel. Biraz dolaş!"
	]
	for i in range(names.size()):
		var npc := StaticBody3D.new()
		npc.name = "NPC_" + str(i + 1)
		npc.set_script(NPC_SCRIPT)
		npc.set("npc_name", names[i])
		npc.set("dialogue", lines[i])
		npc.position = Vector3(5.4 + float(i % 2) * 1.0, 0.0, -27.0 + float(i) * 5.0)
		add_child(npc)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.set("dialog_label", dialog_label)
	player.set("world_controller", self)
	player.position = Vector3(0, 1.2, 8)
	add_child(player)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var info := Label.new()
	info.text = "HÖDÜK MAHALLESİ     GÜN 1"
	info.position = Vector2(24, 18)
	info.add_theme_font_size_override("font_size", 25)
	info.add_theme_color_override("font_color", Color(1.0, 0.91, 0.69))
	layer.add_child(info)
	money_label = Label.new()
	money_label.text = "₺ 1000"
	money_label.position = Vector2(24, 86)
	money_label.add_theme_font_size_override("font_size", 23)
	money_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.62))
	layer.add_child(money_label)
	mission_label = Label.new()
	mission_label.text = "GÖREV: Nuri Baba ile konuş"
	mission_label.position = Vector2(24, 154)
	mission_label.add_theme_font_size_override("font_size", 18)
	mission_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	layer.add_child(mission_label)

	var hint := Label.new()
	hint.text = "GEZ • KEŞFET • KENDİ HİKÂYENİ YAZ"
	hint.position = Vector2(24, 122)
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(0.91, 0.92, 0.87))
	layer.add_child(hint)

	dialog_label = Label.new()
	dialog_label.anchor_left = 0.2
	dialog_label.anchor_right = 0.8
	dialog_label.anchor_top = 0.78
	dialog_label.anchor_bottom = 0.9
	dialog_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialog_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_label.add_theme_font_size_override("font_size", 22)
	dialog_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.73))
	dialog_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	dialog_label.add_theme_constant_override("shadow_offset_x", 2)
	dialog_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(dialog_label)

	var controls := Control.new()
	controls.set_script(CONTROLS_SCRIPT)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(controls)

func _add_box(pos: Vector3, dimensions: Vector3, color: Color, solid: bool = false) -> void:
	var holder: Node3D
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		holder = body
	else:
		holder = MeshInstance3D.new()
	var mesh_instance: MeshInstance3D
	if holder is MeshInstance3D:
		mesh_instance = holder as MeshInstance3D
	else:
		mesh_instance = MeshInstance3D.new()
		holder.add_child(mesh_instance)
	var box := BoxMesh.new()
	box.size = dimensions
	box.material = _material(color)
	mesh_instance.mesh = box
	holder.position = pos
	add_child(holder)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material
