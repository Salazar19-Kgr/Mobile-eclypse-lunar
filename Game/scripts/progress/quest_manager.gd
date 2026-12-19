extends RefCounted
## Misiones principales (data/misiones.json): sigue el progreso, completa y entrega recompensas.
## Tipos de objetivo: hablar, viajar, derrotar, nivel, jefe. El avance se guarda en la partida.

signal mision_cambiada
signal mision_completada(mision)
signal recompensa(gemas, monedas, libros)

var misiones: Array = []
var _save
var _nivel_prom := 1.0
var _nacion_actual := ""

func setup(save, datos: Dictionary) -> void:
	_save = save
	misiones = datos.get("misiones", [])
	if not _save.data.has("misiones"):
		_save.data["misiones"] = {"completadas": [], "progreso": {}}

func _estado() -> Dictionary:
	return _save.data["misiones"]

func completadas() -> int:
	return (_estado()["completadas"] as Array).size()

## Primera mision sin completar (vacio si ya se terminaron todas).
func actual() -> Dictionary:
	var comp: Array = _estado()["completadas"]
	for m in misiones:
		if not (m["id"] in comp):
			return m
	return {}

func meta(m: Dictionary) -> int:
	return int(m["objetivo"].get("cantidad", 1)) if str(m["objetivo"]["tipo"]) == "derrotar" else 1

func progreso(m: Dictionary) -> int:
	var o: Dictionary = m["objetivo"]
	match str(o["tipo"]):
		"nivel":
			return mini(int(_nivel_prom), int(o["valor"]))
		"viajar":
			return 1 if _nacion_actual == str(o["nacion"]) else 0
		_:
			return int(_estado()["progreso"].get(str(m["id"]), 0))

func texto_objetivo(m: Dictionary) -> String:
	var o: Dictionary = m["objetivo"]
	match str(o["tipo"]):
		"hablar":
			return "Habla con Lumi"
		"viajar":
			return "Viaja a %s" % str(o["nacion"]).capitalize()
		"derrotar":
			return "Derrota enemigos en %s  %d/%d" % [str(o["nacion"]).capitalize(), progreso(m), int(o["cantidad"])]
		"nivel":
			return "Llega a nivel %d  (%d/%d)" % [int(o["valor"]), progreso(m), int(o["valor"])]
		"jefe":
			return "Vence al jefe de %s" % str(o["nacion"]).capitalize()
	return ""

func _cumplida(m: Dictionary) -> bool:
	return progreso(m) >= meta(m)

func _sumar(id: String, n: int) -> void:
	var p: Dictionary = _estado()["progreso"]
	p[id] = int(p.get(id, 0)) + n

func derrotado(nacion: String, es_jefe: bool) -> void:
	var m := actual()
	if m.is_empty():
		return
	var o: Dictionary = m["objetivo"]
	if str(o.get("nacion", "")) == nacion:
		if str(o["tipo"]) == "derrotar":
			_sumar(str(m["id"]), 1)
		elif str(o["tipo"]) == "jefe" and es_jefe:
			_sumar(str(m["id"]), 1)
	_revisar()

func nivel(n: float) -> void:
	_nivel_prom = n
	_revisar()

func viaje(nacion: String) -> void:
	_nacion_actual = nacion
	_revisar()

func hablar(con: String) -> void:
	var m := actual()
	if not m.is_empty() and str(m["objetivo"]["tipo"]) == "hablar" and str(m["objetivo"].get("con", "")) == con:
		_sumar(str(m["id"]), 1)
	_revisar()

func _revisar() -> void:
	var guardia := 0
	while guardia < 40:
		guardia += 1
		var m := actual()
		if m.is_empty() or not _cumplida(m):
			break
		_completar(m)
	mision_cambiada.emit()

func _completar(m: Dictionary) -> void:
	(_estado()["completadas"] as Array).append(str(m["id"]))
	var r: Dictionary = m.get("recompensa", {})
	var g := int(r.get("eclypsegemas", 0))
	var mo := int(r.get("monedas", 0))
	var li := int(r.get("libros", 0))
	_save.data["eclypsegemas"] = int(_save.data.get("eclypsegemas", 0)) + g
	_save.data["monedas"] = int(_save.data.get("monedas", 0)) + mo
	_save.data["libros"] = int(_save.data.get("libros", 0)) + li
	_save.guardar()
	mision_completada.emit(m)
	recompensa.emit(g, mo, li)
