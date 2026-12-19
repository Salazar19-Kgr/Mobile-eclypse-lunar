extends RefCounted
## Deseos (gacha). Numeros en data/banners.json. Sin 50/50: el 5 estrellas destacado siempre sale.
## Garantia dura al tiro 60, garantia suave desde el 45, un 4 estrellas cada 10, seleccion a los 180 en el permanente.
## La garantia se comparte entre todos los banners de personaje.

## Rareza del siguiente tiro. r es un numero al azar entre 0 y 1.
static func rareza(sin5: int, sin4: int, r: float, p: Dictionary) -> int:
	var n5 := sin5 + 1
	if n5 >= int(p["garantia_5"]):
		return 5
	var prob5 := float(p["prob_5"])
	if n5 >= int(p["suave_desde"]):
		prob5 += float(p["suave_sube"]) * float(n5 - int(p["suave_desde"]) + 1)
	if r < prob5:
		return 5
	if sin4 + 1 >= int(p["garantia_4"]):
		return 4
	if r < prob5 + float(p["prob_4"]):
		return 4
	return 2

static func clave(banner: Dictionary) -> String:
	return "personaje" if str(banner["tipo"]) == "personaje" else "permanente"

static func estado(save, banner: Dictionary) -> Dictionary:
	if not save.data.has("deseos"):
		save.data["deseos"] = {}
	var d: Dictionary = save.data["deseos"]
	var k := clave(banner)
	if not d.has(k):
		d[k] = {"sin5": 0, "sin4": 0, "sel": 0}
	return d[k]

## Cuanto cuesta tirar n veces con lo que hay (tiradas gratis primero). -1 si no alcanza.
static func costo_gemas(save, n: int, p: Dictionary) -> int:
	var gratis := mini(int(save.data.get("tiradas", 0)), n)
	var c := (n - gratis) * int(p["coste_tirada"])
	return c if c <= int(save.data.get("eclypsegemas", 0)) else -1

static func _pagar(save, n: int, p: Dictionary) -> bool:
	var c := costo_gemas(save, n, p)
	if c < 0:
		return false
	var gratis := mini(int(save.data.get("tiradas", 0)), n)
	save.data["tiradas"] = int(save.data.get("tiradas", 0)) - gratis
	save.data["eclypsegemas"] = int(save.data.get("eclypsegemas", 0)) - c
	return true

static func _elegir(lista: Array, rng: RandomNumberGenerator) -> Variant:
	return lista[rng.randi_range(0, lista.size() - 1)]

static func _item(rar: int, banner: Dictionary, datos: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var p: Dictionary = datos["parametros"]
	var armas: Dictionary = datos["armas_generales"]
	var perm: Dictionary = {}
	for b in datos["banners"]:
		if str(b["tipo"]) == "permanente":
			perm = b
	var es_pj := str(banner["tipo"]) == "personaje"
	if rar == 5:
		if es_pj:
			return {"tipo": "personaje", "id": str(banner["destacado_5"]), "rareza": 5}
		if rng.randf() < 0.2:
			return {"tipo": "arma", "id": str(_elegir(armas["5"], rng)["id"]), "rareza": 5}
		return {"tipo": "personaje", "id": str(_elegir(banner["pool_5"], rng)), "rareza": 5}
	if rar == 4:
		if es_pj and rng.randf() < float(p["prob_destacado_4"]):
			return {"tipo": "personaje", "id": str(_elegir(banner["destacados_4"], rng)), "rareza": 4}
		if rng.randf() < 0.5:
			return {"tipo": "personaje", "id": str(_elegir(perm["pool_4"], rng)), "rareza": 4}
		return {"tipo": "arma", "id": str(_elegir(armas["4"], rng)["id"]), "rareza": 4}
	return {"tipo": "arma", "id": str(_elegir(armas["2"], rng)["id"]), "rareza": 2}

static func _guardar_item(save, it: Dictionary) -> void:
	if str(it["tipo"]) == "personaje":
		if not save.data.has("coleccion"):
			save.data["coleccion"] = []
		var col: Array = save.data["coleccion"]
		if str(it["id"]) in col:
			if not save.data.has("copias"):
				save.data["copias"] = {}
			save.data["copias"][str(it["id"])] = int(save.data["copias"].get(str(it["id"]), 0)) + 1
			it["nuevo"] = false
		else:
			col.append(str(it["id"]))
			save.miembro(str(it["id"]))
			it["nuevo"] = true
	else:
		if not save.data.has("armas_inv"):
			save.data["armas_inv"] = {}
		var inv: Dictionary = save.data["armas_inv"]
		inv[str(it["id"])] = int(inv.get(str(it["id"]), 0)) + 1
		it["nuevo"] = false

## Tira n veces. Devuelve la lista de resultados, o vacia si no alcanzan las gemas.
static func tirar(save, banner: Dictionary, datos: Dictionary, n: int, rng: RandomNumberGenerator) -> Array:
	var p: Dictionary = datos["parametros"]
	if not _pagar(save, n, p):
		return []
	var e := estado(save, banner)
	var res: Array = []
	for i in n:
		var rar := rareza(int(e["sin5"]), int(e["sin4"]), rng.randf(), p)
		var it := _item(rar, banner, datos, rng)
		e["sin5"] = 0 if rar == 5 else int(e["sin5"]) + 1
		e["sin4"] = 0 if rar >= 4 else int(e["sin4"]) + 1
		if clave(banner) == "permanente":
			e["sel"] = int(e["sel"]) + 1
			if int(e["sel"]) >= int(p["seleccion_permanente"]):
				var elegido := str(save.data["deseos"].get("elegido_180", str(banner["pool_5"][0])))
				it = {"tipo": "personaje", "id": elegido, "rareza": 5, "garantia_180": true}
				e["sel"] = 0
				e["sin5"] = 0
		_guardar_item(save, it)
		res.append(it)
	return res
