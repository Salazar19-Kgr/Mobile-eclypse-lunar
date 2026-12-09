extends Node3D
## Camara en tercera persona: sigue al objetivo, gira con el dedo y no atraviesa el terreno (SpringArm3D).

@export var distance := 5.0
@export var height := 1.5
@export var sensitivity := 0.006
@export var follow_speed := 10.0

var target: Node3D
var controls: Control
var pitch := -0.35
var arm: SpringArm3D
var camera: Camera3D

func setup(p_target: Node3D, p_controls: Control, far: float) -> void:
	target = p_target
	controls = p_controls
	arm = SpringArm3D.new()
	arm.spring_length = distance
	arm.margin = 0.3
	arm.collision_mask = 1
	arm.add_excluded_object(target.get_rid())
	add_child(arm)
	camera = Camera3D.new()
	camera.far = far
	camera.fov = 65.0
	arm.add_child(camera)
	camera.current = true
	global_position = target.global_position + Vector3.UP * height

func _process(delta: float) -> void:
	if target == null:
		return
	if controls != null:
		var look: Vector2 = controls.take_look()
		rotation.y -= look.x * sensitivity
		pitch = clampf(pitch - look.y * sensitivity, -1.2, 0.4)
	arm.rotation.x = pitch
	global_position = global_position.lerp(target.global_position + Vector3.UP * height, 1.0 - exp(-follow_speed * delta))
