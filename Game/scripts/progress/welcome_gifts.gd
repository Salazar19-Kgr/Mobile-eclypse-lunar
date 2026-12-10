extends RefCounted
## Regalo de bienvenida: valida la eleccion (1 personaje de 5 estrellas y 3 de 4 estrellas) y lo entrega.
## Cada personaje llega con su arma propia (data/armas.json). Los numeros salen de data/bienvenida.json.

## Devuelve true si la eleccion es valida y se aplico a la partida. Solo se puede hacer una vez.
static func aplicar(save, eleccion: Dictionary, regalo: Dictionary) -> bool:
	if bool(save.data.get("bienvenida_hecha", false)):
		return false
	var o5: Dictionary = regalo["elige_5_estrellas"]
	var o4: Dictionary = regalo["elige_4_estrellas"]
	var cinco := str(eleccion.get("cinco", ""))
	var cuatro: Array = eleccion.get("cuatro", [])
	if not (cinco in o5["opciones"]):
		return false
	if cuatro.size() != int(o4["cantidad"]):
		return false
	var vistos := {}
	for c in cuatro:
		if not (str(c) in o4["opciones"]) or vistos.has(str(c)):
			return false
		vistos[str(c)] = true
	var equipo: Array = []
	for id in regalo.get("equipo_inicial", ["portador"]):
		equipo.append(str(id))
	equipo.append(cinco)
	for c in cuatro:
		equipo.append(str(c))
	save.data["equipo"] = equipo
	save.data["coleccion"] = equipo.duplicate()
	for id in equipo:
		save.miembro(id)
	save.data["eclypsegemas"] = int(save.data.get("eclypsegemas", 0)) + int(regalo["eclypsegemas"])
	save.data["monedas"] = int(save.data.get("monedas", 0)) + int(regalo["monedas"])
	save.data["libros"] = int(save.data.get("libros", 0)) + int(regalo["libros"])
	save.data["bienvenida_hecha"] = true
	return true
