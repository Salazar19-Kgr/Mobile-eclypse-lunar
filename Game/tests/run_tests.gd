extends SceneTree
## Ejecutar: godot --headless --path Game --script res://tests/run_tests.gd
## Sale con codigo 0 si todo pasa y 1 si algo falla.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const Emotions := preload("res://scripts/lumi/lumi_emotions.gd")
const Dialogue := preload("res://scripts/lumi/lumi_dialogue.gd")
const History := preload("res://scripts/lumi/lumi_history.gd")
const PackManager := preload("res://scripts/content/pack_manager.gd")
const QualityProfile := preload("res://scripts/settings/quality_profile.gd")
const CombatMath := preload("res://scripts/combat/combat_math.gd")
const Combatant := preload("res://scripts/combat/combatant.gd")
const Progression := preload("res://scripts/progress/progression.gd")
const SaveGame := preload("res://scripts/progress/save_game.gd")
const SoundSynth := preload("res://scripts/audio/sound_synth.gd")
const TerrainStyles := preload("res://scripts/world/terrain_styles.gd")
const WelcomeGifts := preload("res://scripts/progress/welcome_gifts.gd")
const Gacha := preload("res://scripts/progress/gacha.gd")
const EventManager := preload("res://scripts/progress/event_manager.gd")
const QuestManager := preload("res://scripts/progress/quest_manager.gd")

var _fallos := 0
var _total := 0

func _check(nombre: String, condicion: bool) -> void:
	_total += 1
	if condicion:
		print("OK   ", nombre)
	else:
		_fallos += 1
		print("FALLA ", nombre)

func _init() -> void:
	var gs := GraphicsSettings.new()
	_check("por defecto: calidad baja", gs.quality == "low")
	_check("por defecto: 30 FPS", gs.fps_limit == 30)
	_check("subir calidad pide reinicio", gs.requires_restart("high"))
	_check("misma calidad no pide reinicio", not gs.requires_restart("low"))
	var r := gs.set_quality("high")
	_check("set_quality alta ok y con reinicio", r.ok and r.restart)
	r = gs.set_quality("low")
	_check("bajar calidad es inmediato", r.ok and not r.restart)
	r = gs.set_quality("ultra")
	_check("calidad invalida se rechaza", not r.ok and gs.quality == "low")
	_check("60 FPS permitido", gs.set_fps(60) and gs.fps_limit == 60)
	_check("144 FPS rechazado", not gs.set_fps(144) and gs.fps_limit == 60)
	var ruta := "user://test_graphics.cfg"
	gs.set_quality("medium")
	_check("guardar ajustes", gs.save_to_disk(ruta) == OK)
	var gs2 := GraphicsSettings.new()
	gs2.load_from_disk(ruta)
	_check("cargar ajustes", gs2.quality == "medium" and gs2.fps_limit == 60)
	_pruebas_lumi()
	_pruebas_mundo()
	_pruebas_paquetes()
	_pruebas_combate()
	_pruebas_progreso()
	_pruebas_terreno()
	_pruebas_bienvenida()
	_pruebas_sistemas()
	print("%d pruebas, %d fallos" % [_total, _fallos])
	quit(1 if _fallos > 0 else 0)

func _pruebas_lumi() -> void:
	_check("9 expresiones", Emotions.EXPRESIONES.size() == 9)
	_check("toda accion tiene expresion y movimiento", Emotions.ACCIONES.all(func(a): return Emotions.es_expresion(Emotions.expresion_de(a)) and Emotions.MOVIMIENTO.has(a)))
	var d := Dialogue.new()
	_check("carga dialogos en espanol", d.load_locale("es"))
	_check("idioma inexistente falla", not Dialogue.new().load_locale("zz"))
	_check("existe saludo_inicial", d.has_line("saludo_inicial"))
	_check("siguiente de saludo", d.next_id("saludo_inicial") == "presentacion")
	_check("opcion 0 va a mec_movimiento", d.next_id("presentacion", 0) == "mec_movimiento")
	_check("opcion fuera de rango no avanza", d.next_id("presentacion", 9) == "")
	_check("hay consejos", d.advice_ids().size() >= 3)
	_check("todas las emociones existen", d.ids().all(func(i): return Emotions.es_expresion(str(d.get_line(i).get("emocion", "")))))
	_check("escritura progresiva", Dialogue.visible_chars("hola mundo", 0.1) == 3 and Dialogue.is_finished("hola", 1.0))
	var h := History.new()
	for i in 60:
		h.add("x%d" % i, "t")
	_check("historial limitado a 50", h.entries.size() == 50 and h.entries[0]["id"] == "x10")
	_check("guardar y cargar historial", h.save_to_disk("user://test_hist.json") == OK)
	var h2 := History.new()
	h2.load_from_disk("user://test_hist.json")
	_check("historial recuperado", h2.entries.size() == 50)

func _pruebas_mundo() -> void:
	for q in GraphicsSettings.QUALITIES:
		_check("perfil de calidad %s completo" % q, QualityProfile.PERFILES.has(q) and QualityProfile.for_quality(q).has_all(["shadows", "msaa", "glow", "trees", "far", "particulas"]))
	_check("calidad baja sin sombras ni brillo", not QualityProfile.for_quality("low")["shadows"] and not QualityProfile.for_quality("low")["glow"])
	_check("mas calidad, mas arboles", QualityProfile.for_quality("high")["trees"] > QualityProfile.for_quality("low")["trees"])
	_check("calidad desconocida usa la baja", QualityProfile.for_quality("zzz") == QualityProfile.for_quality("low"))
	var scripts := [
		"res://scripts/main.gd", "res://scripts/world/prototype_world.gd", "res://scripts/player/player.gd",
		"res://scripts/player/camera_rig.gd", "res://scripts/ui/touch_controls.gd", "res://scripts/lumi/lumi_companion.gd",
		"res://scripts/lumi/lumi_ui.gd", "res://scripts/content/pack_downloader.gd", "res://scripts/content/boot_screen.gd",
		"res://scripts/combat/vfx.gd", "res://scripts/combat/enemy.gd", "res://scripts/combat/player_combat.gd",
		"res://scripts/combat/cinematic_player.gd", "res://scripts/combat/character_model.gd", "res://scripts/world/terrain_styles.gd", "res://scripts/ui/welcome_screen.gd", "res://scripts/progress/welcome_gifts.gd", "res://shaders/eclipse.gdshader", "res://shaders/aurora.gdshader", "res://scripts/combat/enemy_spawner.gd", "res://scripts/audio/audio_manager.gd", "res://scripts/ui/title_screen.gd", "res://scripts/ui/combat_hud.gd", "res://scripts/ui/ui_estilo.gd", "res://scripts/progress/quest_manager.gd", "res://scripts/progress/gacha.gd", "res://scripts/progress/event_manager.gd", "res://scripts/ui/menu_screen.gd"]
	for sp in scripts:
		_check("el script carga sin errores: " + sp, load(sp) != null)
	_check("el shader existe", ResourceLoader.exists("res://shaders/toon.gdshader"))

func _pruebas_paquetes() -> void:
	var sha := "a".repeat(64)
	var ok_text := '{"version":1,"base_url":"https://x/","packs":[{"id":"voces","file":"voces_v2.pck","version":2,"bytes":2097152,"sha256":"%s"}]}' % sha
	var m := PackManager.parse_manifest(ok_text)
	_check("lista valida se lee", m["ok"] and m["packs"].size() == 1)
	_check("lista vacia es valida", PackManager.parse_manifest('{"version":1,"base_url":"","packs":[]}')["ok"])
	_check("texto roto se rechaza", not PackManager.parse_manifest("no es json")["ok"])
	_check("hash corto se rechaza", not PackManager.parse_manifest('{"packs":[{"id":"a","file":"a.pck","bytes":5,"sha256":"abc"}]}')["ok"])
	_check("ruta con .. se rechaza", not PackManager.parse_manifest('{"packs":[{"id":"a","file":"../a.pck","bytes":5,"sha256":"%s"}]}' % sha)["ok"])
	_check("falta paquete nuevo", PackManager.needed(m["packs"], {}).size() == 1)
	_check("paquete al dia no se baja", PackManager.needed(m["packs"], {"voces": 2}).size() == 0)
	_check("paquete viejo se actualiza", PackManager.needed(m["packs"], {"voces": 1}).size() == 1)
	_check("suma de bytes", PackManager.total_bytes(m["packs"]) == 2097152)
	_check("formato 2.0 MB", PackManager.format_size(2097152) == "2.0 MB")

func _pruebas_combate() -> void:
	_check("defensa 0 no reduce", is_equal_approx(CombatMath.reduccion_defensa(0.0, 1), 0.0))
	_check("defensa 190 nivel 1 reduce 0.475", is_equal_approx(CombatMath.reduccion_defensa(190.0, 1), 190.0 / 400.0))
	_check("la reduccion nunca pasa de 0.9", CombatMath.reduccion_defensa(100000.0, 1) <= 0.9)
	_check("dano 100 x2 sin defensa = 200", CombatMath.calcular_dano(100.0, 2.0, 0.0, 0.0, 1, 1.0, false) == 200.0)
	_check("reaccion x1.5 = 300", CombatMath.calcular_dano(100.0, 2.0, 0.0, 0.0, 1, 1.5, false) == 300.0)
	_check("critico x1.5 sobre 300 = 450", CombatMath.calcular_dano(100.0, 2.0, 0.0, 0.0, 1, 1.5, true) == 450.0)
	_check("el dano minimo es 1", CombatMath.calcular_dano(1.0, 0.1, 0.0, 99999.0, 1, 1.0, false) == 1.0)
	var f := FileAccess.open("res://data/combate.json", FileAccess.READ)
	var cfg = JSON.parse_string(f.get_as_text())
	var tabla: Array = cfg["reacciones"]
	_check("hay reaccion agua+fuego", CombatMath.buscar_reaccion("water", "fire", tabla).get("id", "") == "bruma")
	_check("la reaccion no depende del orden", CombatMath.buscar_reaccion("fire", "water", tabla).get("id", "") == "bruma")
	_check("mismo elemento no reacciona", CombatMath.buscar_reaccion("fire", "fire", tabla).is_empty())
	_check("sin aura no reacciona", CombatMath.buscar_reaccion("", "fire", tabla).is_empty())
	_check("bruma amplifica el fuego x2", CombatMath.mult_reaccion(CombatMath.buscar_reaccion("water", "fire", tabla), "fire") == 2.0)
	var c := Combatant.new()
	c.vida_max = 100.0
	c.vida = 100.0
	c.escudo = 30.0
	c.recibir_dano(50.0)
	_check("el escudo absorbe primero", c.escudo == 0.0 and c.vida == 80.0)
	c.ganar_energia(1000.0)
	_check("la energia no pasa del maximo", c.energia_llena() and c.energia == c.energia_max)
	_check("primer elemento queda como aura", c.aplicar_elemento("water", tabla).is_empty() and c.aura == "water")
	_check("segundo elemento dispara reaccion y limpia aura", c.aplicar_elemento("fire", tabla).get("id", "") == "bruma" and c.aura == "")

func _pruebas_progreso() -> void:
	var cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/progresion.json"))
	_check("progresion.json carga", typeof(cfg) == TYPE_DICTIONARY)
	_check("tope del rango 0 = 8", Progression.tope(0, cfg) == 8)
	_check("el tope nunca pasa de 100", Progression.tope(50, cfg) == 100)
	_check("rango maximo = 12", Progression.rango_max(cfg) == 12 and Progression.tope(12, cfg) == 100)
	_check("nivel 1 rango 0 conserva la base", Progression.stats({"vida": 1000, "ataque": 26, "defensa": 60}, 1, 0, cfg)["vida"] == 1000.0)
	_check("subir nivel aumenta las estadisticas", Progression.stats({"vida": 1000, "ataque": 26, "defensa": 60}, 50, 0, cfg)["ataque"] > 26.0)
	_check("subir rango aumenta las estadisticas", Progression.stats({"vida": 1000, "ataque": 26, "defensa": 60}, 8, 1, cfg)["vida"] > Progression.stats({"vida": 1000, "ataque": 26, "defensa": 60}, 8, 0, cfg)["vida"])
	_check("enemigo en su nivel de referencia conserva su base", Progression.enemy_stats({"vida": 180, "ataque": 35, "defensa": 20}, 1, 1, cfg)["vida"] == 180.0)
	_check("enemigo de mayor nivel es mas fuerte", Progression.enemy_stats({"vida": 180, "ataque": 35, "defensa": 20}, 1, 20, cfg)["vida"] > 180.0)
	_check("la experiencia necesaria crece", Progression.xp_siguiente(50, cfg) > Progression.xp_siguiente(10, cfg))
	_check("el costo de ascender crece", Progression.costo_ascension(5, cfg) > Progression.costo_ascension(0, cfg))
	_check("nivel de enemigo se limita al rango de la nacion", Progression.nivel_enemigo(80.0, 1, 16) == 16 and Progression.nivel_enemigo(0.0, 1, 16) == 1)
	var ruta := "user://prueba_progreso.json"
	var g := SaveGame.new()
	g.nuevo("Ana")
	g.miembro("portador")["nivel"] = 7
	g.marcar_derrotado("lunaria_00", 123.0)
	g.guardar(ruta)
	var h := SaveGame.new()
	_check("la partida se carga", h.cargar(ruta))
	_check("la partida conserva nombre, nivel y enemigos caidos", h.nombre() == "Ana" and int(h.miembro("portador")["nivel"]) == 7 and h.derrotado("lunaria_00") == 123.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	for n in ["golpe", "tajo", "habilidad", "gran_poder", "reaccion", "nivel", "dano", "cambio", "muerte", "ui"]:
		var w := SoundSynth.crear(n)
		_check("sonido %s generado" % n, w != null and w.data.size() > 100)

func _pruebas_terreno() -> void:
	var datos = JSON.parse_string(FileAccess.get_file_as_string("res://data/progresion.json"))
	for id in datos["naciones"]:
		var tema: Dictionary = datos["naciones"][id]["tema"]
		var estilo := str(tema["estilo"])
		var sem := int(tema["semilla"])
		var n1 := TerrainStyles.ruido(sem, 0.012)
		var n2 := TerrainStyles.ruido(sem + 1, 0.035)
		var n3 := TerrainStyles.ruido(sem + 2, 0.02)
		var ok := true
		var min_h := 1000.0
		var max_h := -1000.0
		for x in range(-90, 91, 15):
			for z in range(-90, 91, 15):
				var h := TerrainStyles.altura(estilo, float(x), float(z), n1, n2, n3)
				if is_nan(h) or is_inf(h):
					ok = false
				min_h = minf(min_h, h)
				max_h = maxf(max_h, h)
		_check("relieve %s (%s) sin valores invalidos" % [id, estilo], ok)
		_check("relieve %s tiene variacion" % id, max_h - min_h > 4.0)
		_check("el inicio de %s es suelo firme" % id, TerrainStyles.altura(estilo, 0.0, 0.0, n1, n2, n3) > -1.0)
		if estilo == "islas_cielo":
			_check("el inicio de las islas del cielo esta dentro de la isla", TerrainStyles.mascara(0.0, 0.0, n1, n2) >= TerrainStyles.UMBRAL_ISLA)

func _pruebas_bienvenida() -> void:
	var inv := SaveGame.new()
	inv.nuevo_invitado()
	_check("el invitado usa su propio archivo y esta marcado", inv.es_invitado() and inv.ruta == SaveGame.RUTA_INVITADO and inv.ruta != SaveGame.RUTA)
	var regalo = JSON.parse_string(FileAccess.get_file_as_string("res://data/bienvenida.json"))
	var buena := {"cinco": "iskra_dorrel", "cuatro": ["selenia_vael", "orsolo_marek", "brogan_tull"]}
	var g := SaveGame.new()
	g.nuevo("Ana")
	_check("eleccion valida se aplica", WelcomeGifts.aplicar(g, buena, regalo))
	_check("el equipo queda con Portador, el de 5 y los 3 de 4 estrellas", g.data["equipo"] == ["portador", "iskra_dorrel", "selenia_vael", "orsolo_marek", "brogan_tull"])
	_check("llegan las eclypsegemas del regalo", int(g.data["eclypsegemas"]) == int(regalo["eclypsegemas"]))
	_check("no se puede reclamar dos veces", not WelcomeGifts.aplicar(g, buena, regalo))
	var h := SaveGame.new()
	h.nuevo("Ben")
	_check("5 estrellas fuera de la lista se rechaza", not WelcomeGifts.aplicar(h, {"cinco": "selenia_vael", "cuatro": ["orsolo_marek", "brogan_tull", "mirel_zandra"]}, regalo))
	_check("repetir un personaje de 4 estrellas se rechaza", not WelcomeGifts.aplicar(h, {"cinco": "iskra_dorrel", "cuatro": ["orsolo_marek", "orsolo_marek", "brogan_tull"]}, regalo))
	_check("menos de 3 de 4 estrellas se rechaza", not WelcomeGifts.aplicar(h, {"cinco": "iskra_dorrel", "cuatro": ["orsolo_marek"]}, regalo))
	_check("un rechazo no entrega nada", int(h.data["eclypsegemas"]) == 0 and not bool(h.data["bienvenida_hecha"]))
	var st := Progression.stats({"vida": 1000, "ataque": 26, "defensa": 60}, 1, 0, {}, 8.0)
	_check("el arma suma ataque", st["ataque"] == 34.0)


func _leer(ruta: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(ruta))

func _pruebas_sistemas() -> void:
	var bn := _leer("res://data/banners.json")
	var p: Dictionary = bn["parametros"]
	_check("deseos: tiro 60 sin 5 estrellas es 5 estrellas", Gacha.rareza(59, 0, 0.999, p) == 5)
	_check("deseos: sin suerte nunca pasa del tiro 60", Gacha.rareza(58, 0, 0.999, p) != 5)
	_check("deseos: cada 10 sale un 4 estrellas", Gacha.rareza(0, 9, 0.999, p) == 4)
	_check("deseos: tiro normal malo es 2 estrellas", Gacha.rareza(0, 0, 0.999, p) == 2)
	var g := SaveGame.new()
	g.nuevo("T")
	g.data["eclypsegemas"] = 450
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var res := Gacha.tirar(g, bn["banners"][0], bn, 10, rng)
	_check("deseos: 10 tiros cuestan 450 y devuelven 10", res.size() == 10 and int(g.data["eclypsegemas"]) == 0)
	_check("deseos: sin gemas no tira", Gacha.tirar(g, bn["banners"][0], bn, 1, rng).is_empty())
	g.data["tiradas"] = 2
	_check("deseos: las tiradas gratis se usan primero", Gacha.costo_gemas(g, 2, p) == 0)
	var ev: Dictionary = _leer("res://data/eventos.json")["eventos"][0]
	var s := SaveGame.new()
	s.nuevo("E")
	var dia := 86400.0
	var t0 := 1000000.0
	EventManager.estado(s, ev["id"], t0)
	_check("eventos: el dia 1 se puede reclamar", 1 in EventManager.reclamables(ev, EventManager.estado(s, ev["id"], t0), t0, dia))
	var t5 := t0 + 4.5 * dia
	_check("eventos: los dias perdidos se recuperan", EventManager.reclamables(ev, EventManager.estado(s, ev["id"], t0), t5, dia).size() == 5)
	var r := EventManager.reclamar(s, ev, 1, t5, dia)
	_check("eventos: reclamar da gemas", int(r.get("eclypsegemas", 0)) > 0 and int(s.data["eclypsegemas"]) == int(r["eclypsegemas"]))
	_check("eventos: no se reclama dos veces", EventManager.reclamar(s, ev, 1, t5, dia).is_empty())
	var tfin := t0 + (float(ev["duracion_dias"]) + 5.0) * dia
	_check("eventos: tras terminar, en gracia aun se reclama", 30 in EventManager.reclamables(ev, EventManager.estado(s, ev["id"], t0), tfin, dia))
	var tmuy := t0 + (float(ev["duracion_dias"]) + float(ev["gracia_dias"]) + 2.0) * dia
	_check("eventos: pasada la gracia se cierra", EventManager.reclamables(ev, EventManager.estado(s, ev["id"], t0), tmuy, dia).is_empty())
	var q := QuestManager.new()
	var m := SaveGame.new()
	m.nuevo("Q")
	q.setup(m, {"misiones": [
		{"id": "a", "nacion": "lunaria", "titulo": "A", "objetivo": {"tipo": "hablar", "con": "lumi"}, "recompensa": {"eclypsegemas": 10, "monedas": 5, "libros": 1}},
		{"id": "b", "nacion": "lunaria", "titulo": "B", "objetivo": {"tipo": "derrotar", "nacion": "lunaria", "cantidad": 2}, "recompensa": {"eclypsegemas": 20, "monedas": 0, "libros": 0}}]})
	_check("misiones: empieza en la primera", q.actual()["id"] == "a")
	q.derrotado("lunaria", false)
	_check("misiones: no avanza sin cumplir", q.actual()["id"] == "a")
	q.hablar("lumi")
	_check("misiones: hablar completa y da recompensa", q.actual()["id"] == "b" and int(m.data["eclypsegemas"]) == 10)
	q.derrotado("lunaria", false)
	q.derrotado("lunaria", false)
	_check("misiones: derrotar 2 completa la ultima", q.actual().is_empty() and int(m.data["eclypsegemas"]) == 30)
