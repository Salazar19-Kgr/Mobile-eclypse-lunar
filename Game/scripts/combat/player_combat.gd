extends Node
## Combate del jugador: ataque basico en combo, habilidad elemental con enfriamiento y gran poder con cinematica.
## Los numeros salen de data/personajes.json y data/combate.json.

const Combatant := preload("res://scripts/combat/combatant.gd")
const CombatMath := preload("res://scripts/combat/combat_math.gd")
const Vfx := preload("res://scripts/combat/vfx.gd")
const Cinematic := preload("res://scripts/combat/cinematic_player.gd")

signal vida_cambiada(vida, maxima)
signal energia_cambiada(energia, maxima)
signal habilidad_enfriando(restante, total)
signal botin(monedas, libros)
signal mensaje(texto)
signal peligro
signal victoria

var stats := Combatant.new()
var player: CharacterBody3D
var mundo: Node
var rig: Node3D
var perfil := {}
var cfg := {}
var tabla: Array = []
var pj := {}
var cine := Cinematic.new()
var color := Color.WHITE
var forma := "anillo"
var monedas := 0
var libros := 0

var _combo := 0
var _combo_t := 0.0
var _atk_cd := 0.0
var _cd_hab := 0.0
var _inv := 0.0
var _avisado := false
var _spawn := Vector3.ZERO

func setup(p_player: CharacterBody3D, p_pj: Dictionary, p_cfg: Dictionary, p_mundo: Node, p_rig: Node3D, p_perfil: Dictionary) -> void:
	player = p_player
	pj = p_pj
	cfg = p_cfg["constantes"]
	tabla = p_cfg["reacciones"]
	mundo = p_mundo
	rig = p_rig
	perfil = p_perfil
	var e: Dictionary = p_pj["estadisticas_nivel1"]
	stats.nombre = str(p_pj["nombre"])
	stats.nivel = 1
	stats.elemento = str(p_pj["elemento"])
	stats.vida_max = float(e["vida"])
	stats.vida = stats.vida_max
	stats.ataque = float(e["ataque"])
	stats.defensa = float(e["defensa"])
	stats.energia_max = float(p_pj["gran_poder"]["energia"])
	var el: Dictionary = p_cfg["elementos"][stats.elemento]
	color = Color(str(el["color"]))
	forma = str(el["forma"])
	_spawn = player.global_position
	add_child(cine)
	vida_cambiada.emit(stats.vida, stats.vida_max)
	energia_cambiada.emit(stats.energia, stats.energia_max)

func registrar_enemigo(e: Node) -> void:
	e.murio.connect(_al_morir)

func _al_morir(e) -> void:
	if str(e.def.get("drop", "")) == "monedas":
		monedas += 1
	elif str(e.def.get("drop", "")) == "libros":
		libros += 1
	botin.emit(monedas, libros)
	stats.ganar_energia(cfg["energia_por_golpe"])
	energia_cambiada.emit(stats.energia, stats.energia_max)
	if get_tree().get_nodes_in_group("enemigos").is_empty():
		mensaje.emit("Claro despejado")
		victoria.emit()

func _enemigos_en(radio: float) -> Array:
	var r: Array = []
	for e in get_tree().get_nodes_in_group("enemigos"):
		if e.stats.vivo() and e.global_position.distance_to(player.global_position) <= radio:
			r.append(e)
	return r

func _frente() -> Vector3:
	return player.global_transform.basis.z

func _mirar_al_mas_cercano(radio: float) -> void:
	var mejor: Node3D = null
	var md := radio
	for e in _enemigos_en(radio):
		var d: float = e.global_position.distance_to(player.global_position)
		if d < md:
			md = d
			mejor = e
	if mejor != null:
		var v := mejor.global_position - player.global_position
		player.rotation.y = atan2(v.x, v.z)

func atacar() -> void:
	if _atk_cd > 0.0 or cine.activa or not stats.vivo():
		return
	var golpes: Array = pj["ataque_basico"]["golpes"]
	var alcance: float = float(pj["ataque_basico"]["alcance"])
	var idx := _combo % golpes.size()
	var fuerte := idx == golpes.size() - 1
	_combo += 1
	_combo_t = 1.0
	_atk_cd = 0.55 if fuerte else 0.35
	_mirar_al_mas_cercano(alcance * 2.0)
	Vfx.tajo(player, color, fuerte)
	for e in _enemigos_en(alcance):
		var v: Vector3 = e.global_position - player.global_position
		v.y = 0.0
		if v.length() < 0.5 or v.normalized().dot(_frente()) > 0.1:
			_golpear(e, float(golpes[idx]), "", fuerte)

func habilidad() -> void:
	if _cd_hab > 0.0 or cine.activa or not stats.vivo():
		return
	var h: Dictionary = pj["habilidad"]
	_cd_hab = float(h["enfriamiento_s"])
	var alcance := float(h["alcance"])
	_mirar_al_mas_cercano(alcance * 1.5)
	var centro := player.global_position + _frente() * alcance * 0.5
	Vfx.estilo(mundo, forma, centro, color, alcance, perfil)
	Vfx.sacudir(rig, 0.08, 0.25)
	for e in _enemigos_en(alcance):
		_golpear(e, float(h["multiplicador"]), stats.elemento, true)
	stats.ganar_energia(cfg["energia_por_habilidad"])
	energia_cambiada.emit(stats.energia, stats.energia_max)

func gran_poder() -> void:
	if cine.activa or not stats.vivo() or not stats.energia_llena():
		return
	stats.energia = 0.0
	energia_cambiada.emit(stats.energia, stats.energia_max)
	cine.reproducir(mundo, rig, color, str(pj["gran_poder"]["nombre"]), _liberar)

func _liberar() -> void:
	var g: Dictionary = pj["gran_poder"]
	var radio := float(g["radio"])
	Vfx.estilo(mundo, forma, player.global_position, color, radio, perfil)
	Vfx.anillo(mundo, player.global_position + Vector3.UP * 0.1, Color.WHITE, radio * 1.3, perfil, 0.7)
	for e in _enemigos_en(radio):
		_golpear(e, float(g["multiplicador"]), stats.elemento, true)

func _golpear(e: Node, mult: float, elemento: String, fuerte: bool) -> void:
	var critico := randf() < float(cfg["probabilidad_critico"])
	var reaccion := {}
	if elemento != "":
		reaccion = e.stats.aplicar_elemento(elemento, tabla)
	var mr := CombatMath.mult_reaccion(reaccion, elemento)
	var d := CombatMath.calcular_dano(stats.ataque, mult, 0.0, e.stats.defensa, e.stats.nivel, mr, critico, float(cfg["dano_critico"]))
	var pos: Vector3 = e.global_position
	e.recibir_golpe(d, elemento, reaccion, critico)
	stats.ganar_energia(cfg["energia_por_golpe"])
	energia_cambiada.emit(stats.energia, stats.energia_max)
	if not reaccion.is_empty():
		_efecto_reaccion(reaccion, e, d, pos)
	if fuerte:
		Vfx.parada(self, 0.05)
		Vfx.sacudir(rig, 0.05, 0.15)

func _efecto_reaccion(r: Dictionary, e: Node, d: float, pos: Vector3) -> void:
	match str(r.get("tipo", "")):
		"semilla":
			if is_instance_valid(e) and e.stats.vivo():
				e.recibir_golpe(floorf(d * float(r.get("dano_extra", 0.8))), "nature", {}, false)
		"escudo":
			stats.escudo = stats.vida_max * float(r.get("porcentaje", 0.2))
			stats.escudo_t = float(r.get("duracion_s", 6.0))
			mensaje.emit("Coraza")
		"dispersion":
			var radio := float(r.get("radio", 5.0))
			for o in get_tree().get_nodes_in_group("enemigos"):
				if o != e and o.stats.vivo() and o.global_position.distance_to(pos) <= radio:
					o.recibir_golpe(maxf(1.0, floorf(d * float(r.get("dano_mult", 0.3)))), "", {}, false)

## Lo llaman los enemigos: el dano baja con la defensa y hay un instante de invulnerabilidad.
func recibir_dano(ataque_bruto: float, _elemento: String, _nivel_atacante: int) -> void:
	if _inv > 0.0 or cine.activa or not stats.vivo():
		return
	var red := CombatMath.reduccion_defensa(stats.defensa, stats.nivel)
	var d := maxf(1.0, floorf(ataque_bruto * (1.0 - red)))
	stats.recibir_dano(d)
	_inv = float(cfg["invulnerable_tras_golpe_s"])
	Vfx.numero(mundo, player.global_position + Vector3.UP * 2.0, str(int(d)), Color(1.0, 0.45, 0.4), false)
	vida_cambiada.emit(stats.vida, stats.vida_max)
	if stats.vida / stats.vida_max < 0.3 and not _avisado:
		_avisado = true
		peligro.emit()
	if not stats.vivo():
		_derrota()

func _derrota() -> void:
	mensaje.emit("Caiste... vuelves al inicio")
	stats.vida = stats.vida_max
	stats.escudo = 0.0
	_avisado = false
	player.global_position = _spawn
	player.velocity = Vector3.ZERO
	vida_cambiada.emit(stats.vida, stats.vida_max)

func _process(delta: float) -> void:
	_atk_cd = maxf(0.0, _atk_cd - delta)
	_inv = maxf(0.0, _inv - delta)
	if _combo_t > 0.0:
		_combo_t -= delta
		if _combo_t <= 0.0:
			_combo = 0
	if _cd_hab > 0.0:
		_cd_hab = maxf(0.0, _cd_hab - delta)
	habilidad_enfriando.emit(_cd_hab, float(pj["habilidad"]["enfriamiento_s"]))
	stats.tick(delta)
	if stats.vida / stats.vida_max > 0.5:
		_avisado = false

## Teclas para probar en PC: J ataque, K habilidad, L gran poder.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_J:
				atacar()
			KEY_K:
				habilidad()
			KEY_L:
				gran_poder()
