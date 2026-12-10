extends CharacterBody3D
## Protagonista provisional: se mueve con el joystick (o las flechas del teclado), salta y mira hacia donde camina.

@export var speed := 5.5
@export var jump_velocity := 6.5

var controls: Control          ## touch_controls.gd
var camera_rig: Node3D         ## camera_rig.gd
var combate: Node              ## player_combat.gd
var _jump := false
var _gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))

func jump() -> void:
	_jump = true

func _physics_process(delta: float) -> void:
	if global_position.y < -30.0 and combate != null:
		combate.reaparecer()
		return
	var input := Vector2.ZERO
	if controls != null:
		input = controls.move_vector
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var yaw := 0.0
	if camera_rig != null:
		yaw = camera_rig.rotation.y
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var k := 1.0 - exp(-12.0 * delta)
	velocity.x = lerpf(velocity.x, dir.x * speed, k)
	velocity.z = lerpf(velocity.z, dir.z * speed, k)
	if is_on_floor():
		if _jump or Input.is_action_just_pressed("ui_accept"):
			velocity.y = jump_velocity
	else:
		velocity.y -= _gravity * delta
	_jump = false
	move_and_slide()
	if dir.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-10.0 * delta))
