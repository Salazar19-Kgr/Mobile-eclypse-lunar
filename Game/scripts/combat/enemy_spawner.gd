extends Node
## Reparte los enemigos de una nacion por el mapa y los hace reaparecer con el reloj real.
## La hora en que cae cada uno se guarda en la partida, asi que tambien reaparecen con el juego cerrado.
## La cantidad, los niveles y los tiempos salen de data/progresion.json.

const EnemyScript := preload("res://scripts/combat/enemy.gd")
const Progression := preload("res://scripts/progress/progression.gd")

var mundo: Node3D
var objetivo: Node3D
var combate: Node
var cfg := {}
var prog := {}
var guardado
signal enemigo_derrotado(nacion, es_jefe)

var nacion := "lunaria"
var _variantes: Array = []
var _jefe := {}
var _puntos: Array = []
var _acum := 0.0

func setup(p_mundo: Node3D, p_objetivo: Node3D, p_combate: Node, p_cfg: Dictionary, p_enemigos: Array, p_prog: Dictionary, p_guardado, p_nacion: String) -> void:
	mundo = p_mundo
	objetivo = p_objetivo
	combate = p_combate
	cfg = p_cfg
	prog = p_prog
	guardado = p_guardado
	nacion = p_nacion
	for e in p_enemigos:
		if e["nacion"] != nacion:
			continue
		if e.get("jefe", false):
			_jefe = e
		else:
			_variantes.append(e)
	if _variantes.is_empty():
		return
	var n := int(prog["naciones"][nacion]["enemigos"])
	for i in n:
		var id := "%s_%02d" % [nacion, i]
		_puntos.append({"id": id, "def": _variantes[i % _variantes.size()], "pos": _posicion(id, 16.0, 80.0), "jefe": false, "pendiente": false})
	if not _jefe.is_empty():
		var idj := "%s_jefe" % nacion
		_puntos.append({"id": idj, "def": _jefe, "pos": _posicion(idj, 62.0, 80.0), "jefe": true, "pendiente": false})
	var ahora := Time.get_unix_time_from_system()
	for p in _puntos:
		var t: float = guardado.derrotado(p["id"])
		if t > 0.0 and ahora < t + _espera(p):
			p["pendiente"] = true
		else:
			_aparecer(p)

func _espera(p: Dictionary) -> float:
	var s := float(prog["reaparicion_jefe_s"]) if p["jefe"] else float(prog["reaparicion_s"])
	if bool(prog.get("modo_prueba", false)):
		var prueba := float(prog["prueba_reaparicion_s"])
		s = prueba * 3.0 if p["jefe"] else prueba
	return s

func _posicion(id: String, rmin: float, rmax: float) -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var x := 0.0
	var z := 0.0
	for _i in 30:
		var ang := rng.randf() * TAU
		var r := rng.randf_range(rmin, rmax)
		x = cos(ang) * r
		z = sin(ang) * r
		if mundo.punto_valido(x, z):
			break
	return Vector3(x, mundo.height_at(x, z) + 1.0, z)

func _nivel(p: Dictionary) -> int:
	var rango: Dictionary = prog["naciones"][nacion]
	var n := Progression.nivel_enemigo(combate.nivel_promedio(), int(rango["nivel_min"]), int(rango["nivel_max"]))
	if p["jefe"]:
		n = mini(n + 3, 100)
	return n

func _aparecer(p: Dictionary) -> void:
	var def: Dictionary = p["def"]
	var en := CharacterBody3D.new()
	en.set_script(EnemyScript)
	mundo.add_child(en)
	var col := Color(str(cfg["elementos"][def["elemento"]]["color"]))
	en.configurar(def, objetivo, col, cfg["reacciones"], _nivel(p), prog)
	en.global_position = p["pos"]
	p["pendiente"] = false
	guardado.limpiar_derrotado(p["id"])
	combate.registrar_enemigo(en)
	en.murio.connect(func(_e) -> void:
		p["pendiente"] = true
		guardado.marcar_derrotado(p["id"], Time.get_unix_time_from_system())
		guardado.guardar()
		enemigo_derrotado.emit(nacion, bool(p["jefe"])))

func _process(delta: float) -> void:
	_acum += delta
	if _acum < 2.0:
		return
	_acum = 0.0
	var ahora := Time.get_unix_time_from_system()
	for p in _puntos:
		if not p["pendiente"]:
			continue
		var t: float = guardado.derrotado(p["id"])
		if ahora >= t + _espera(p) and objetivo.global_position.distance_to(p["pos"]) > 14.0:
			_aparecer(p)
