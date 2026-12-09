extends Node3D
## Lumi flotando junto al jugador. Escena esperada: este nodo con un hijo "Visual" (Node3D) donde ira el modelo o los sprites.
## Sigue al objetivo con suavidad, se mantiene a un lado de la camara para no taparla y no atraviesa paredes.

const Emotions := preload("res://scripts/lumi/lumi_emotions.gd")

signal accion_cambiada(accion: String, expresion: String)

@export var target_path: NodePath
@export var side_offset := 0.9      ## metros a la derecha de la camara
@export var height_offset := 1.9    ## metros sobre el jugador
@export var depth_offset := 0.6     ## metros mas lejos que el jugador, para no taparlo
@export var follow_speed := 4.0
@export var bob_amplitude := 0.08
@export var bob_speed := 1.6
@export var wall_margin := 0.3
@export var max_distance := 8.0
@export_flags_3d_physics var wall_mask := 1

var accion_actual := "aparecer"
var presente := true
var _t := 0.0
var _tween: Tween

func _process(delta: float) -> void:
	var target := get_node_or_null(target_path) as Node3D
	if target == null:
		return
	_t += delta
	var desired := _avoid_walls(target, _desired_position(target))
	if global_position.distance_to(target.global_position) > max_distance:
		global_position = desired
	else:
		global_position = global_position.lerp(desired, 1.0 - exp(-follow_speed * delta))
	var visual := get_node_or_null("Visual") as Node3D
	if visual != null:
		visual.position.y = sin(_t * bob_speed) * bob_amplitude

func _desired_position(target: Node3D) -> Vector3:
	var right := Vector3.RIGHT
	var forward := Vector3.FORWARD
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		right = cam.global_transform.basis.x
		forward = -cam.global_transform.basis.z
		right.y = 0.0
		forward.y = 0.0
		right = right.normalized()
		forward = forward.normalized()
	return target.global_position + right * side_offset + forward * depth_offset + Vector3.UP * height_offset

func _avoid_walls(target: Node3D, desired: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var from := target.global_position + Vector3.UP * 1.4
	var query := PhysicsRayQueryParameters3D.create(from, desired, wall_mask)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return desired
	return hit.position + hit.normal * wall_margin

## Lanza una accion (saludo, sorpresa, celebracion...) con su movimiento y su expresion.
func play_action(accion: String) -> void:
	if not Emotions.es_accion(accion):
		return
	accion_actual = accion
	accion_cambiada.emit(accion, Emotions.expresion_de(accion))
	var visual := get_node_or_null("Visual") as Node3D
	if visual == null:
		return
	var receta: Array = Emotions.MOVIMIENTO[accion]
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var dur: float = receta[3]
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(visual, "scale", Vector3.ONE * float(receta[0]), dur * 0.4)
	_tween.parallel().tween_property(visual, "rotation_degrees:z", float(receta[1]), dur * 0.4)
	if float(receta[2]) != 0.0:
		_tween.parallel().tween_property(visual, "rotation_degrees:y", float(receta[2]), dur)
	if accion != "desaparecer":
		_tween.tween_property(visual, "scale", Vector3.ONE, dur * 0.6)
		_tween.parallel().tween_property(visual, "rotation_degrees:z", 0.0, dur * 0.6)
		_tween.tween_callback(func(): visual.rotation_degrees.y = 0.0)

func aparecer() -> void:
	visible = true
	presente = true
	play_action("aparecer")

func desaparecer() -> void:
	presente = false
	play_action("desaparecer")
	await get_tree().create_timer(float(Emotions.MOVIMIENTO["desaparecer"][3])).timeout
	if not presente:
		visible = false
