extends Node
## Cinematica del gran poder, estilo pelicula: camara lenta, barras de cine, tinte del elemento,
## acercamiento de camara, titulo de la tecnica, destello y liberacion del golpe.
## Usa tiempo real (ignora la camara lenta) para que su duracion no cambie.

const Vfx := preload("res://scripts/combat/vfx.gd")

var activa := false

func reproducir(mundo: Node, rig: Node3D, color: Color, titulo: String, liberar: Callable) -> void:
	if activa:
		return
	activa = true
	var capa := CanvasLayer.new()
	capa.layer = 20
	mundo.add_child(capa)
	var barra_a := _rect(capa, Color.BLACK)
	var barra_b := _rect(capa, Color.BLACK)
	barra_a.set_anchors_preset(Control.PRESET_TOP_WIDE)
	barra_b.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	barra_a.offset_bottom = 0.0
	barra_b.offset_top = 0.0
	var tinte := _rect(capa, Color(color.r, color.g, color.b, 0.0))
	tinte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var flash := _rect(capa, Color(1, 1, 1, 0.0))
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tit := Label.new()
	tit.text = titulo
	tit.set_anchors_preset(Control.PRESET_CENTER)
	tit.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tit.add_theme_font_size_override("font_size", 46)
	tit.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	tit.add_theme_color_override("font_outline_color", color.darkened(0.5))
	tit.add_theme_constant_override("outline_size", 12)
	tit.modulate.a = 0.0
	capa.add_child(tit)

	Engine.time_scale = 0.3
	var cam: Camera3D = rig.camera if rig != null and rig.get("camera") != null else null
	var tw := capa.create_tween().set_ignore_time_scale(true).set_parallel(true)
	tw.tween_property(barra_a, "offset_bottom", 90.0, 0.35)
	tw.tween_property(barra_b, "offset_top", -90.0, 0.35)
	tw.tween_property(tinte, "color:a", 0.22, 0.4)
	tw.tween_property(tit, "modulate:a", 1.0, 0.3).set_delay(0.15)
	if cam != null:
		tw.tween_property(cam, "fov", 42.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if rig != null:
		tw.tween_property(rig, "rotation:y", rig.rotation.y + 0.5, 0.9)

	await mundo.get_tree().create_timer(0.55, true, false, true).timeout
	liberar.call()
	var tf := capa.create_tween().set_ignore_time_scale(true)
	tf.tween_property(flash, "color:a", 0.9, 0.04)
	tf.tween_property(flash, "color:a", 0.0, 0.35)
	Vfx.sacudir(rig, 0.25, 0.5)

	await mundo.get_tree().create_timer(0.7, true, false, true).timeout
	Engine.time_scale = 1.0
	var tr := capa.create_tween().set_ignore_time_scale(true).set_parallel(true)
	tr.tween_property(barra_a, "offset_bottom", 0.0, 0.3)
	tr.tween_property(barra_b, "offset_top", 0.0, 0.3)
	tr.tween_property(tinte, "color:a", 0.0, 0.3)
	tr.tween_property(tit, "modulate:a", 0.0, 0.3)
	if cam != null:
		tr.tween_property(cam, "fov", 65.0, 0.4)
	await mundo.get_tree().create_timer(0.4, true, false, true).timeout
	capa.queue_free()
	activa = false

func _rect(padre: Node, c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(r)
	return r
