extends SceneTree
## Ejecutar: godot --headless --path Game --script res://tests/run_tests.gd
## Sale con codigo 0 si todo pasa y 1 si algo falla.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const Emotions := preload("res://scripts/lumi/lumi_emotions.gd")
const Dialogue := preload("res://scripts/lumi/lumi_dialogue.gd")
const History := preload("res://scripts/lumi/lumi_history.gd")
const QualityProfile := preload("res://scripts/settings/quality_profile.gd")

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
		_check("perfil de calidad %s completo" % q, QualityProfile.PERFILES.has(q) and QualityProfile.for_quality(q).has_all(["shadows", "msaa", "glow", "trees", "far"]))
	_check("calidad baja sin sombras ni brillo", not QualityProfile.for_quality("low")["shadows"] and not QualityProfile.for_quality("low")["glow"])
	_check("mas calidad, mas arboles", QualityProfile.for_quality("high")["trees"] > QualityProfile.for_quality("low")["trees"])
	_check("calidad desconocida usa la baja", QualityProfile.for_quality("zzz") == QualityProfile.for_quality("low"))
	var scripts := [
		"res://scripts/main.gd", "res://scripts/world/prototype_world.gd", "res://scripts/player/player.gd",
		"res://scripts/player/camera_rig.gd", "res://scripts/ui/touch_controls.gd", "res://scripts/lumi/lumi_companion.gd",
		"res://scripts/lumi/lumi_ui.gd"]
	for sp in scripts:
		_check("el script carga sin errores: " + sp, load(sp) != null)
	_check("el shader existe", ResourceLoader.exists("res://shaders/toon.gdshader"))
