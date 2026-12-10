extends CharacterBody3D
## Enemigo basico: persigue al jugador, avisa 0.5 s antes de golpear (telegrafo) y reacciona a los elementos.
## Se crea con configurar(); sus datos salen de data/enemigos.json.

const Combatant := preload("res://scripts/combat/combatant.gd")
const Vfx := preload("res://scripts/combat/vfx.gd")
const Progression := preload("res://scripts/progress/progression.gd")

signal murio(enemigo)

const AGGRO := 14.0
const ALCANCE := 1.9
const TELEGRAFO := 0.5
const VELOCIDAD := 3.2

var stats := Combatant.new()
var def := {}
var objetivo: Node3D
var color := Color.WHITE
var tabla: Array = []
var es_jefe := false

var _mat: StandardMaterial3D
var _barra: Label3D
var _cd := 1.0
var _tele := 0.0
var _cargando := false
var _lento := 0.0
var _congelado := 0.0
var _quemadura := 0.0
var _q_tick := 0.0
var _muerto := false
var _boss_t := 4.0
var _fase2 := false
var _gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))

func configurar(p_def: Dictionary, p_objetivo: Node3D, p_color: Color, p_tabla: Array, p_nivel: int = -1, p_prog: Dictionary = {}) -> void:
	def = p_def
	objetivo = p_objetivo
	color = p_color
	tabla = p_tabla
	var ref := int(def.get("nivel_recomendado", 1))
	var nv := p_nivel if p_nivel > 0 else ref
	var st := Progression.enemy_stats(def["estadisticas_base"], ref, nv, p_prog)
	stats.nombre = "%s (Nv %d)" % [str(def["nombre"]), nv]
	stats.nivel = nv
	stats.elemento = str(def["elemento"])
	stats.vida_max = float(st["vida"])
	stats.vida = stats.vida_max
	stats.ataque = float(st["ataque"])
	stats.defensa = float(st["defensa"])
	es_jefe = bool(def.get("jefe", false))
	add_to_group("enemigos")
	collision_layer = 2
	collision_mask = 1
	_construir()

func _construir() -> void:
	var s := 2.2 if es_jefe else 1.0
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4 * s
	cap.height = 1.5 * s
	cs.shape = cap
	cs.position.y = 0.75 * s
	add_child(cs)
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = color
	_mat.roughness = 0.8
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4 * s
	cm.height = 1.5 * s
	cm.material = _mat
	mi.mesh = cm
	mi.position.y = 0.75 * s
	add_child(mi)
	_barra = Label3D.new()
	_barra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_barra.no_depth_test = true
	_barra.pixel_size = 0.01
	_barra.font_size = 40
	_barra.outline_size = 10
	_barra.position.y = 1.9 * s
	add_child(_barra)
	_actualizar_barra()

func _actualizar_barra() -> void:
	var f := clampf(stats.vida / stats.vida_max, 0.0, 1.0)
	var n := int(round(f * 10.0))
	_barra.text = "%s\n[%s%s]" % [stats.nombre, "#".repeat(n), "-".repeat(10 - n)]
	_barra.modulate = color.lightened(0.4)

func _physics_process(delta: float) -> void:
	if _muerto:
		return
	stats.tick(delta)
	_efectos(delta)
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0
	var mover := Vector3.ZERO
	_cd -= delta
	if objetivo != null and _congelado <= 0.0:
		var hacia := objetivo.global_position - global_position
		hacia.y = 0.0
		var dist := hacia.length()
		var aggro := AGGRO * (1.6 if es_jefe else 1.0)
		if dist < aggro:
			rotation.y = atan2(hacia.x, hacia.z)
			if es_jefe:
				_jefe_ataques(delta, dist)
			if _cargando:
				_tele -= delta
				if _tele <= 0.0:
					_golpear(dist)
			elif dist > ALCANCE:
				mover = hacia.normalized() * VELOCIDAD * (0.5 if _lento > 0.0 else 1.0)
			elif _cd <= 0.0:
				_cargando = true
				_tele = TELEGRAFO
				_mat.emission_enabled = true
				_mat.emission = Color(1.0, 0.15, 0.1)
	velocity.x = mover.x
	velocity.z = mover.z
	move_and_slide()

## Jefe: marca zonas en el suelo que explotan tras 1.3 s. Con menos de la mitad de vida entra en furia (mas rapido y mas zonas).
func _jefe_ataques(delta: float, dist: float) -> void:
	_boss_t -= delta
	if not _fase2 and stats.vida < stats.vida_max * 0.5:
		_fase2 = true
		Vfx.numero(get_parent(), global_position + Vector3.UP * 4.5, "¡Furia!", Color(1.0, 0.4, 0.3), true)
	if _boss_t > 0.0 or dist > 22.0 or objetivo == null:
		return
	_boss_t = 4.0 if _fase2 else 7.0
	var centros: Array = [objetivo.global_position]
	if _fase2:
		centros.append(objetivo.global_position + Vector3(randf_range(-6.0, 6.0), 0.0, randf_range(-6.0, 6.0)))
	for c in centros:
		_zona(c, 6.0 if _fase2 else 4.5)

func _zona(c: Vector3, radio: float) -> void:
	var padre := get_parent()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.2, 0.15, 0.3)
	var cil := CylinderMesh.new()
	cil.top_radius = radio
	cil.bottom_radius = radio
	cil.height = 0.05
	cil.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cil
	padre.add_child(mi)
	mi.global_position = c + Vector3.UP * 0.1
	var tw := mi.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.75, 1.3)
	tw.tween_callback(func() -> void:
		var alvo := objetivo
		if alvo != null and is_instance_valid(alvo) and not _muerto:
			var d := alvo.global_position - c
			d.y = 0.0
			var comb = alvo.get("combate")
			if d.length() <= radio and comb != null:
				comb.recibir_dano(stats.ataque * 1.8, stats.elemento, stats.nivel)
		Vfx.columna(padre, c, color, radio * 0.6)
		Vfx.rafaga(padre, c + Vector3.UP, color, 24, 8.0)
		mi.queue_free())

func _golpear(_dist: float) -> void:
	_cargando = false
	_cd = 1.8 if not es_jefe else 1.3
	_mat.emission_enabled = false
	if objetivo == null:
		return
	var d := (objetivo.global_position - global_position)
	d.y = 0.0
	var c = objetivo.get("combate")
	if d.length() <= ALCANCE * 1.4 and c != null:
		c.recibir_dano(stats.ataque, stats.elemento, stats.nivel)

func _efectos(delta: float) -> void:
	if _congelado > 0.0:
		_congelado -= delta
		_mat.albedo_color = Color(0.7, 0.92, 1.0)
		if _congelado <= 0.0:
			_mat.albedo_color = color
	if _lento > 0.0:
		_lento -= delta
	if _quemadura > 0.0:
		_quemadura -= delta
		_q_tick -= delta
		if _q_tick <= 0.0:
			_q_tick = 1.0
			recibir_golpe(maxf(1.0, floorf(stats.vida_max * 0.03)), "fire", {}, false)

## Aplica un golpe ya calculado por el jugador y los efectos de su reaccion.
func recibir_golpe(dano: float, elemento: String, reaccion: Dictionary, critico: bool) -> void:
	if _muerto:
		return
	stats.recibir_dano(dano)
	var base := Color(1.0, 0.9, 0.4) if critico else Color.WHITE
	Vfx.numero(get_parent(), global_position + Vector3.UP * 2.3, str(int(dano)), base, critico)
	if not reaccion.is_empty():
		Vfx.numero(get_parent(), global_position + Vector3.UP * 3.0, str(reaccion.get("nombre", "")), Color(1.0, 0.8, 0.3), true)
		match str(reaccion.get("tipo", "")):
			"congelar":
				_congelado = float(reaccion.get("duracion_s", 2.0))
			"ralentizar":
				_lento = float(reaccion.get("duracion_s", 4.0))
			"quemadura":
				_quemadura = float(reaccion.get("duracion_s", 4.0))
				_q_tick = 0.0
	if _congelado <= 0.0:
		_mat.emission_enabled = true
		_mat.emission = Color(1, 1, 1)
		var tw := create_tween()
		tw.tween_interval(0.08)
		tw.tween_callback(func() -> void:
			if is_instance_valid(self) and not _cargando:
				_mat.emission_enabled = false)
	_actualizar_barra()
	if not stats.vivo():
		_morir()

func _morir() -> void:
	_muerto = true
	remove_from_group("enemigos")
	Vfx.rafaga(get_parent(), global_position + Vector3.UP, color, 24, 7.0)
	murio.emit(self)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.4)
	tw.tween_callback(queue_free)
