extends RefCounted
## Efectos visuales ligeros hechos por codigo (particulas, anillos, columnas, tajos, numeros de dano, sacudida).
## Pensados para movil: pocas particulas y mallas simples. El arte final los sustituira o los mejorara.

static func _mat(color: Color, alpha := 1.0, emision := 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	return m

static func rafaga(padre: Node, pos: Vector3, color: Color, cantidad: int, velocidad := 6.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = maxi(cantidad, 4)
	p.lifetime = 0.7
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = velocidad * 0.5
	p.initial_velocity_max = velocidad
	p.gravity = Vector3(0.0, -4.0, 0.0)
	var m := SphereMesh.new()
	m.radius = 0.07
	m.height = 0.14
	m.material = _mat(color)
	p.mesh = m
	padre.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)

static func anillo(padre: Node, pos: Vector3, color: Color, radio: float, _perfil: Dictionary = {}, dur := 0.45) -> void:
	var mi := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.92
	t.outer_radius = 1.0
	var mat := _mat(color, 0.9)
	t.material = mat
	mi.mesh = t
	mi.scale = Vector3.ONE * 0.2
	padre.add_child(mi)
	mi.global_position = pos
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * radius, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)

static func columna(padre: Node, pos: Vector3, color: Color, radio: float, dur := 0.6) -> void:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radio * 0.35
	c.bottom_radius = radio * 0.5
	c.height = 9.0
	var mat := _mat(color, 0.55)
	c.material = mat
	mi.mesh = c
	mi.scale = Vector3(1.0, 0.05, 1.0)
	padre.add_child(mi)
	mi.global_position = pos + Vector3.UP * 0.2
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "scale:y", 1.0, dur * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)

## Efecto grande segun la forma del elemento: anillo, columna o espiral.
static func estilo(padre: Node, forma: String, pos: Vector3, color: Color, radio: float, perfil: Dictionary) -> void:
	var n: int = int(perfil.get("particulas", 24))
	rafaga(padre, pos + Vector3.UP, color, n, 9.0)
	match forma:
		"columna":
			columna(padre, pos, color, radio * 0.5)
			anillo(padre, pos + Vector3.UP * 0.1, color, radio)
		"espiral":
			for i in 3:
				var tw := padre.create_tween()
				tw.tween_interval(0.12 * i)
				tw.tween_callback(anillo.bind(padre, pos + Vector3.UP * (0.3 + 0.5 * i), color, radio * (0.6 + 0.2 * i)))
		_:
			anillo(padre, pos + Vector3.UP * 0.1, color, radio)
			anillo(padre, pos + Vector3.UP * 0.1, Color.WHITE, radio * 0.7, {}, 0.3)
	var luz := OmniLight3D.new()
	luz.light_color = color
	luz.omni_range = radio * 1.5
	luz.light_energy = 6.0
	padre.add_child(luz)
	luz.global_position = pos + Vector3.UP * 1.5
	var tl := luz.create_tween()
	tl.tween_property(luz, "light_energy", 0.0, 0.5)
	tl.tween_callback(luz.queue_free)

## Tajo del arma: una barra luminosa que barre delante del jugador.
static func tajo(jugador: Node3D, color: Color, fuerte: bool) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(1.9 if fuerte else 1.4, 0.05, 0.22)
	var mat := _mat(color, 0.95)
	b.material = mat
	mi.mesh = b
	mi.position = Vector3(0.0, 0.9, 0.9)
	mi.rotation_degrees.y = -70.0
	jugador.add_child(mi)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "rotation_degrees:y", 70.0, 0.16)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.2)
	tw.chain().tween_callback(mi.queue_free)

static func numero(padre: Node, pos: Vector3, texto: String, color: Color, grande: bool) -> void:
	var l := Label3D.new()
	l.text = texto
	l.modulate = color
	l.outline_modulate = Color(0.02, 0.04, 0.12)
	l.outline_size = 12
	l.font_size = 64 if grande else 44
	l.pixel_size = 0.008
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	padre.add_child(l)
	l.global_position = pos
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 1.2, 0.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)

## Sacudida de camara: mueve el desplazamiento de la camara unas decimas de segundo.
static func sacudir(rig: Node3D, intensidad: float, dur: float) -> void:
	if rig == null or rig.get("camera") == null:
		return
	var cam: Camera3D = rig.camera
	var tw := cam.create_tween().set_ignore_time_scale(true)
	var pasos := 6
	for i in pasos:
		var f := 1.0 - float(i) / pasos
		tw.tween_property(cam, "h_offset", randf_range(-1.0, 1.0) * intensidad * f, dur / pasos)
		tw.parallel().tween_property(cam, "v_offset", randf_range(-1.0, 1.0) * intensidad * f, dur / pasos)
	tw.tween_property(cam, "h_offset", 0.0, 0.03)
	tw.parallel().tween_property(cam, "v_offset", 0.0, 0.03)

## Parada de impacto: congela el tiempo una fraccion de segundo para dar peso al golpe.
static func parada(nodo: Node, dur: float) -> void:
	if Engine.time_scale < 0.99:
		return
	Engine.time_scale = 0.05
	await nodo.get_tree().create_timer(dur, true, false, true).timeout
	if Engine.time_scale < 0.2:
		Engine.time_scale = 1.0
