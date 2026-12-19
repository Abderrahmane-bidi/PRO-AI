extends CharacterBody3D

const SPEED := 6.5
const JUMP_VELOCITY := 5.2
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	body_mesh.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.04, 0.48, 1.0)
	material.metallic = 0.18
	material.roughness = 0.35
	body_mesh.material_override = material
	body_mesh.position.y = 0.9
	add_child(body_mesh)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 3.6, 8.5)
	camera.rotation_degrees.x = -20
	camera.current = true
	add_child(camera)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
	if direction.length() > 0.01:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 0.18)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 1.8)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 1.8)
	move_and_slide()
