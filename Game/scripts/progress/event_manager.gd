extends RefCounted
## Eventos sin perdidas (data/eventos.json): calendario con dias recuperables y plazo de gracia tras terminar.
## Dias reclamables: del 1 al dia actual que no se hayan reclamado, hasta que pase duracion + gracia.

static func estado(save, id: String, ahora: float) -> Dictionary:
	if not save.data.has("eventos"):
		save.data["eventos"] = {}
	var d: Dictionary = save.data["eventos"]
	if not d.has(id):
		d[id] = {"inicio": ahora, "reclamados": []}
	return d[id]

static func dia_actual(ev: Dictionary, st: Dictionary, ahora: float, seg_dia: float) -> int:
	var n := int(floor((ahora - float(st["inicio"])) / seg_dia)) + 1
	return clampi(n, 1, int(ev["duracion_dias"]))

static func abierto(ev: Dictionary, st: Dictionary, ahora: float, seg_dia: float) -> bool:
	return ahora <= float(st["inicio"]) + float(int(ev["duracion_dias"]) + int(ev.get("gracia_dias", 0))) * seg_dia

static func terminado(ev: Dictionary, st: Dictionary, ahora: float, seg_dia: float) -> bool:
	return ahora > float(st["inicio"]) + float(ev["duracion_dias"]) * seg_dia

static func reclamables(ev: Dictionary, st: Dictionary, ahora: float, seg_dia: float) -> Array:
	var res: Array = []
	if not abierto(ev, st, ahora, seg_dia):
		return res
	var hoy := dia_actual(ev, st, ahora, seg_dia)
	var primero := 1 if bool(ev.get("recuperar_dias_perdidos", false)) else hoy
	if terminado(ev, st, ahora, seg_dia):
		primero = 1
		hoy = int(ev["duracion_dias"])
	for d in range(primero, hoy + 1):
		if not (d in st["reclamados"]):
			res.append(d)
	return res

## Lo que da un dia. Solo recursos que el juego ya sabe entregar.
static func recompensa_de(ev: Dictionary, dia: int) -> Dictionary:
	var origen: Dictionary = {}
	if ev.has("dias"):
		for r in ev["dias"]:
			if int(r["dia"]) == dia:
				origen = r
	else:
		origen = ev.get("recompensas", {})
	var res: Dictionary = {}
	for k in ["eclypsegemas", "monedas", "libros"]:
		if origen.has(k):
			res[k] = int(origen[k])
	var t := int(origen.get("tiradas", origen.get("tiradas_gratis", 0)))
	if t > 0:
		res["tiradas"] = t
	return res

static func reclamar(save, ev: Dictionary, dia: int, ahora: float, seg_dia: float) -> Dictionary:
	var st := estado(save, str(ev["id"]), ahora)
	if not (dia in reclamables(ev, st, ahora, seg_dia)):
		return {}
	var r := recompensa_de(ev, dia)
	if r.is_empty():
		return {}
	(st["reclamados"] as Array).append(dia)
	for k in r:
		save.data[k] = int(save.data.get(k, 0)) + int(r[k])
	return r
