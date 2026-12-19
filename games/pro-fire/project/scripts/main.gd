extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
	_build_world()
	_build_player()
	_build_hud()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025, 0.045, 0.08)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.75, 1.0)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -25, 0)
	sun.light_energy = 1.3
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "ArenaGround"
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 90)
	ground_mesh.mesh = plane
	ground_mesh.material_override = _material(Color(0.12, 0.22, 0.18))
	ground.add_child(ground_mesh)
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(90, 0.2, 90)
	ground_collision.shape = ground_shape
	ground_collision.position.y = -0.1
	ground.add_child(ground_collision)
	add_child(ground)

	var cover_positions: Array[Vector3] = [Vector3(7, 1, 4), Vector3(-8, 1, -5), Vector3(3, 1, -10), Vector3(-12, 1, 9), Vector3(13, 1, -12), Vector3(-15, 1, -15)]
	for p in cover_positions:
		var block := StaticBody3D.new()
		block.position = p
		var block_mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(3, 2, 3)
		block_mesh.mesh = box
		block_mesh.material_override = _material(Color(0.12, 0.28, 0.43))
		block.add_child(block_mesh)
		var block_collision := CollisionShape3D.new()
		var block_shape := BoxShape3D.new()
		block_shape.size = Vector3(3, 2, 3)
		block_collision.shape = block_shape
		block.add_child(block_collision)
		add_child(block)

func _build_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.2, 0)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)

func _make_action_button(parent: Control, label_text: String, action: String, pos: Vector2, size: Vector2) -> void:
	var button := Button.new()
	button.text = label_text
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 22)
	button.modulate = Color(0.78, 0.9, 1.0, 0.92)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)

	var title := Label.new()
	title.text = "PRO FIRE  |  TRAINING ARENA"
	title.position = Vector2(22, 18)
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0))
	ui.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Prototype 0.2  •  Offline"
	subtitle.position = Vector2(24, 50)
	subtitle.add_theme_font_size_override("font_size", 15)
	ui.add_child(subtitle)

	_make_action_button(ui, "◀", "move_left", Vector2(24, 500), Vector2(68, 62))
	_make_action_button(ui, "▶", "move_right", Vector2(164, 500), Vector2(68, 62))
	_make_action_button(ui, "▲", "move_forward", Vector2(94, 432), Vector2(68, 62))
	_make_action_button(ui, "▼", "move_back", Vector2(94, 568), Vector2(68, 62))
	_make_action_button(ui, "JUMP", "jump", Vector2(1050, 500), Vector2(150, 90))

	var help := Label.new()
	help.text = "Touch buttons / WASD or arrows • Space to jump"
	help.position = Vector2(24, 680)
	help.add_theme_font_size_override("font_size", 14)
	ui.add_child(help)
