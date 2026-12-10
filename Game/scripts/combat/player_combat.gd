extends Node
## Combate del jugador con equipo de varios personajes.
## Reglas: ataque basico en combo (fisico); HABILIDAD (fisica, con enfriamiento) que CARGA el gran poder;
## GRAN PODER = la habilidad elemental, con cinematica; la energia no se pierde si no se usa.
## Los elementos solo los aplican los grandes poderes, asi que las reacciones salen al combinar los de dos personajes.

const Combatant := preload("res://scripts/combat/combatant.gd")
const CombatMath := preload("res://scripts/combat/combat_math.gd")
const Vfx := preload("res://scripts/combat/vfx.gd")
const Cinematic := preload("res://scripts/combat/cinematic_player.gd")
const CharacterModel := preload("res://scripts/combat/character_model.gd")
const Progression := preload("res://scripts/progress/progression.gd")

signal vida_cambiada(vida, maxima)
signal energia_cambiada(energia, maxima)
signal habilidad_enfriando(restante, total)
signal miembro_estado(indice, vida_frac, energia_frac, vivo)
signal equipo_cambiado(indice)
signal botin(monedas, libros)
signal mensaje(texto)
signal progreso_cambiado(nombre, nivel, rango, xp, xp_sig, tope, costo)
signal gemas_cambiadas(cantidad)
signal peligro
signal victoria

var miembros: Array = []
var activo := 0
var stats: Combatant:
	get:
		return miembros[activo]["stats"]
var pj: Dictionary:
	get:
		return miembros[activo]["pj"]
var color: Color:
	get:
		return miembros[activo]["color"]
var forma: String:
	get:
		return miembros[activo]["forma"]
var modelo: Node3D:
	get:
		return miembros[activo]["modelo"]

var player: CharacterBody3D
var mundo: Node
var rig: Node3D
var perfil := {}
var cfg := {}
var tabla: Array = []
var cine := Cinematic.new()
var prog := {}
var guardado
var audio: Node

var _combo := 0
var _combo_t := 0.0
var _atk_cd := 0.0
var _cambio_cd := 0.0
var _inv := 0.0
var _avisado := false
var _spawn := Vector3.ZERO

func setup(p_player: CharacterBody3D, p_pjs: Array, p_cfg: Dictionary, p_mundo: Node, p_rig: Node3D, p_perfil: Dictionary, p_prog: Dictionary, p_guardado) -> void:
	prog = p_prog
	guardado = p_guardado
	player = p_player
	cfg = p_cfg["constantes"]
	tabla = p_cfg["reacciones"]
	mundo = p_mundo
	rig = p_rig
	perfil = p_perfil
	_spawn = player.global_position
	for p in p_pjs:
		var s := Combatant.new()
		var info: Dictionary = guardado.miembro(str(p["id"]))
		var st := Progression.stats(p["estadisticas_nivel1"], int(info["nivel"]), int(info["rango"]), prog, float(p.get("arma_ataque", 0.0)))
		s.nombre = str(p["nombre"])
		s.nivel = int(info["nivel"])
		s.elemento = str(p["elemento"])
		s.vida_max = float(st["vida"])
		s.vida = s.vida_max
		s.ataque = float(st["ataque"])
		s.defensa = float(st["defensa"])
		s.energia_max = float(p["gran_poder"]["energia"])
		var el: Dictionary = p_cfg["elementos"][s.elemento]
		var col := Color(str(el["color"]))
		var m := CharacterModel.new()
		player.add_child(m)
		m.construir(str(p["id"]), col, str(p["arma"]))
		m.visible = false
		miembros.append({"pj": p, "stats": s, "color": col, "forma": str(el["forma"]), "modelo": m, "cd": 0.0, "info": info})
	add_child(cine)
	_activar(0)

func _activar(i: int) -> void:
	activo = i
	for j in miembros.size():
		miembros[j]["modelo"].visible = (j == i)
		_emitir(j)
	equipo_cambiado.emit(i)

func _emitir(i: int) -> void:
	var s: Combatant = miembros[i]["stats"]
	miembro_estado.emit(i, s.vida / s.vida_max, s.energia / s.energia_max, s.vivo())
	if i == activo:
		vida_cambiada.emit(s.vida, s.vida_max)
		energia_cambiada.emit(s.energia, s.energia_max)
		_emitir_progreso()

func cambiar(i: int) -> void:
	if i == activo or i < 0 or i >= miembros.size() or cine.activa or _cambio_cd > 0.0:
		return
	if not miembros[i]["stats"].vivo():
		return
	_cambio_cd = 0.8
	_snd("cambio")
	_voz_de(i, "cambio")
	Vfx.rafaga(mundo, player.global_position + Vector3.UP, miembros[i]["color"], 16, 5.0)
	_activar(i)

func nivel_promedio() -> float:
	var t := 0.0
	for m in miembros:
		t += float(m["info"]["nivel"])
	return t / float(maxi(miembros.size(), 1))

func _emitir_progreso() -> void:
	var info: Dictionary = miembros[activo]["info"]
	var n := int(info["nivel"])
	var r := int(info["rango"])
	progreso_cambiado.emit(str(pj["nombre"]).split(" ")[0], n, r, int(info["xp"]), Progression.xp_siguiente(n, prog), Progression.tope(r, prog), Progression.costo_ascension(r, prog))
	botin.emit(int(guardado.data.get("monedas", 0)), int(guardado.data.get("libros", 0)))
	gemas_cambiadas.emit(int(guardado.data.get("eclypsegemas", 0)))

## Recalcula las estadisticas de un personaje tras subir de nivel o rango, conservando su proporcion de vida.
func _recalcular(i: int) -> void:
	var m: Dictionary = miembros[i]
	var s: Combatant = m["stats"]
	var info: Dictionary = m["info"]
	var frac := s.vida / s.vida_max
	var st := Progression.stats(m["pj"]["estadisticas_nivel1"], int(info["nivel"]), int(info["rango"]), prog, float(m["pj"].get("arma_ataque", 0.0)))
	s.nivel = int(info["nivel"])
	s.vida_max = float(st["vida"])
	s.vida = maxf(1.0, s.vida_max * frac) if s.vivo() else 0.0
	s.ataque = float(st["ataque"])
	s.defensa = float(st["defensa"])

func _dar_xp(i: int, cantidad: int) -> void:
	var info: Dictionary = miembros[i]["info"]
	var tope := Progression.tope(int(info["rango"]), prog)
	if int(info["nivel"]) >= tope:
		return
	info["xp"] = int(info["xp"]) + cantidad
	var subio := false
	while int(info["nivel"]) < tope and int(info["xp"]) >= Progression.xp_siguiente(int(info["nivel"]), prog):
		info["xp"] = int(info["xp"]) - Progression.xp_siguiente(int(info["nivel"]), prog)
		info["nivel"] = int(info["nivel"]) + 1
		subio = true
	if int(info["nivel"]) >= tope:
		info["xp"] = 0
	if subio:
		_recalcular(i)
		var nom := str(miembros[i]["pj"]["nombre"]).split(" ")[0]
		mensaje.emit("%s sube a nivel %d%s" % [nom, int(info["nivel"]), " (tope: asciende)" if int(info["nivel"]) >= tope else ""])
		if i == activo:
			_snd("nivel")
			_voz("nivel")
	_emitir(i)

## Gasta todos los libros en experiencia para el personaje en juego.
func usar_libros() -> void:
	var n := int(guardado.data.get("libros", 0))
	if n <= 0:
		mensaje.emit("No tienes libros")
		return
	guardado.data["libros"] = 0
	_dar_xp(activo, n * int(prog.get("xp_por_libro", 50)))
	guardado.guardar()
	_emitir_progreso()

## Sube el rango del personaje en juego (cuesta monedas) para poder pasar de su tope de nivel.
func ascender() -> void:
	var info: Dictionary = miembros[activo]["info"]
	var r := int(info["rango"])
	if int(info["nivel"]) < Progression.tope(r, prog):
		mensaje.emit("Aun no llegas al tope de nivel")
		return
	if r >= Progression.rango_max(prog):
		mensaje.emit("Rango maximo")
		return
	var costo := Progression.costo_ascension(r, prog)
	if int(guardado.data.get("monedas", 0)) < costo:
		mensaje.emit("Necesitas %d monedas" % costo)
		return
	guardado.data["monedas"] = int(guardado.data["monedas"]) - costo
	info["rango"] = r + 1
	_recalcular(activo)
	mensaje.emit("Ascendiste: nuevo tope de nivel %d" % Progression.tope(r + 1, prog))
	_snd("nivel")
	_voz("nivel")
	guardado.guardar()
	_emitir(activo)

func _snd(n: String) -> void:
	if audio != null:
		audio.play(n)

func _voz(linea: String) -> void:
	if audio != null:
		audio.voz(str(pj["id"]), linea)

func registrar_enemigo(e: Node) -> void:
	e.murio.connect(_al_morir)

func _al_morir(e) -> void:
	var d := str(e.def.get("drop", ""))
	var niv: int = e.stats.nivel
	if d == "monedas":
		guardado.data["monedas"] = int(guardado.data.get("monedas", 0)) + Progression.monedas_drop(niv, prog)
	elif d == "libros":
		guardado.data["libros"] = int(guardado.data.get("libros", 0)) + Progression.libros_drop(niv)
	elif d == "jefe":
		guardado.data["monedas"] = int(guardado.data.get("monedas", 0)) + Progression.monedas_drop(niv, prog) * 10
		guardado.data["libros"] = int(guardado.data.get("libros", 0)) + Progression.libros_drop(niv) * 5
	_snd("muerte")
	botin.emit(int(guardado.data["monedas"]), int(guardado.data["libros"]))
	var xp := Progression.xp_recompensa(niv, prog)
	for i in miembros.size():
		if miembros[i]["stats"].vivo():
			_dar_xp(i, xp)
	guardado.guardar()
	if get_tree().get_nodes_in_group("enemigos").is_empty():
		mensaje.emit("Claro despejado")
		_voz("victoria")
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
	var a_distancia := alcance > 4.0
	_combo += 1
	_combo_t = 1.0
	_atk_cd = 0.55 if fuerte else 0.4
	_mirar_al_mas_cercano(alcance * 1.5)
	modelo.play("ataque", idx)
	Vfx.tajo(player, color, fuerte)
	_snd("tajo")
	if fuerte:
		_voz("ataque")
	await get_tree().create_timer(0.15).timeout
	var objetivos: Array = []
	for e in _enemigos_en(alcance):
		var v: Vector3 = e.global_position - player.global_position
		v.y = 0.0
		if v.length() < 0.5 or v.normalized().dot(_frente()) > 0.1:
			objetivos.append(e)
	if a_distancia and objetivos.size() > 1:
		objetivos.sort_custom(func(a, b) -> bool: return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
		objetivos = [objetivos[0]]
	for e in objetivos:
		if a_distancia:
			Vfx.rafaga(mundo, e.global_position + Vector3.UP, color, 8, 4.0)
		_golpear(e, float(golpes[idx]), "", fuerte)

## Habilidad: dano fisico en area y carga el gran poder del personaje.
func habilidad() -> void:
	var m: Dictionary = miembros[activo]
	if m["cd"] > 0.0 or cine.activa or not stats.vivo():
		return
	var h: Dictionary = pj["habilidad"]
	m["cd"] = float(h["enfriamiento_s"])
	var alcance := float(h["alcance"])
	_mirar_al_mas_cercano(alcance * 1.5)
	modelo.play("habilidad")
	_snd("habilidad")
	_voz("habilidad")
	stats.ganar_energia(float(cfg["energia_por_habilidad"]))
	_emitir(activo)
	await get_tree().create_timer(0.4).timeout
	var centro := player.global_position + _frente() * alcance * 0.5
	var plata := Color(0.85, 0.92, 1.0)
	Vfx.anillo(mundo, centro + Vector3.UP * 0.1, plata, alcance)
	Vfx.rafaga(mundo, centro + Vector3.UP, plata, int(perfil.get("particulas", 24)), 7.0)
	Vfx.sacudir(rig, 0.08, 0.25)
	for e in _enemigos_en(alcance):
		_golpear(e, float(h["multiplicador"]), "", true)

## Gran poder: la habilidad elemental. Gasta toda la carga y aplica el elemento del personaje.
func gran_poder() -> void:
	if cine.activa or not stats.vivo() or not stats.energia_llena():
		return
	stats.energia = 0.0
	_emitir(activo)
	modelo.play("gran_poder")
	_voz("gran_poder")
	cine.reproducir(mundo, rig, color, str(pj["gran_poder"]["nombre"]), _liberar)

func _liberar() -> void:
	_snd("gran_poder")
	var g: Dictionary = pj["gran_poder"]
	var radio := float(g["radio"])
	Vfx.estilo(mundo, forma, player.global_position, color, radio, perfil)
	Vfx.anillo(mundo, player.global_position + Vector3.UP * 0.1, Color.WHITE, radio * 1.3, perfil, 0.7)
	for e in _enemigos_en(radio):
		_golpear(e, float(g["multiplicador"]), stats.elemento, true)

func _golpear(e: Node, mult: float, elemento: String, fuerte: bool) -> void:
	if not is_instance_valid(e) or not e.stats.vivo():
		return
	var critico := randf() < float(cfg["probabilidad_critico"])
	var reaccion := {}
	if elemento != "":
		reaccion = e.stats.aplicar_elemento(elemento, tabla)
	var mr := CombatMath.mult_reaccion(reaccion, elemento)
	var d := CombatMath.calcular_dano(stats.ataque, mult, 0.0, e.stats.defensa, e.stats.nivel, mr, critico, float(cfg["dano_critico"]))
	var pos: Vector3 = e.global_position
	e.recibir_golpe(d, elemento, reaccion, critico)
	_snd("golpe")
	if not reaccion.is_empty():
		_snd("reaccion")
		_efecto_reaccion(reaccion, e, d, pos)
	if fuerte:
		Vfx.parada(self, 0.05)
		Vfx.sacudir(rig, 0.05, 0.15)

func _efecto_reaccion(r: Dictionary, e: Node, d: float, pos: Vector3) -> void:
	var col := Color(1.0, 0.85, 0.4)
	Vfx.rafaga(mundo, pos + Vector3.UP, col, 20, 8.0)
	Vfx.anillo(mundo, pos + Vector3.UP * 0.3, col, 2.5)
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
	modelo.play("dano")
	_snd("dano")
	_voz("dano")
	Vfx.numero(mundo, player.global_position + Vector3.UP * 2.0, str(int(d)), Color(1.0, 0.45, 0.4), false)
	_emitir(activo)
	if stats.vivo():
		if stats.vida / stats.vida_max < 0.3 and not _avisado:
			_avisado = true
			peligro.emit()
		return
	_cae_el_activo()

func _voz_de(i: int, linea: String) -> void:
	if audio != null:
		audio.voz(str(miembros[i]["pj"]["id"]), linea)

func _cae_el_activo() -> void:
	_voz("cae")
	mensaje.emit("%s cae" % str(pj["nombre"]).split(" ")[0])
	for i in miembros.size():
		if miembros[i]["stats"].vivo():
			_cambio_cd = 0.0
			_activar(i)
			return
	_derrota()

func reaparecer() -> void:
	player.global_position = _spawn
	player.velocity = Vector3.ZERO
	mensaje.emit("Caiste al vacio")

func _derrota() -> void:
	mensaje.emit("El equipo cae... vuelves al inicio")
	for m in miembros:
		m["stats"].vida = m["stats"].vida_max
		m["stats"].escudo = 0.0
	_avisado = false
	player.global_position = _spawn
	player.velocity = Vector3.ZERO
	_activar(0)

func _process(delta: float) -> void:
	_atk_cd = maxf(0.0, _atk_cd - delta)
	_inv = maxf(0.0, _inv - delta)
	_cambio_cd = maxf(0.0, _cambio_cd - delta)
	if _combo_t > 0.0:
		_combo_t -= delta
		if _combo_t <= 0.0:
			_combo = 0
	for m in miembros:
		m["cd"] = maxf(0.0, m["cd"] - delta)
		m["stats"].tick(delta)
	habilidad_enfriando.emit(miembros[activo]["cd"], float(pj["habilidad"]["enfriamiento_s"]))
	if stats.vida / stats.vida_max > 0.5:
		_avisado = false

## Teclas para probar en PC: J ataque, K habilidad, L gran poder, 1 a 4 cambiar de personaje.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_J:
				atacar()
			KEY_K:
				habilidad()
			KEY_L:
				gran_poder()
			KEY_1:
				cambiar(0)
			KEY_2:
				cambiar(1)
			KEY_3:
				cambiar(2)
			KEY_4:
				cambiar(3)
			KEY_5:
				cambiar(4)
