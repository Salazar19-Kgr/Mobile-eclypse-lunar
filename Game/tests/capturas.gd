extends SceneTree
## Saca capturas del juego (una serie por nacion) para poder verlo sin tener el telefono delante.
## Se ejecuta en CI con un monitor virtual: godot --path Game --script res://tests/capturas.gd
## Guarda en la carpeta de la variable CAPTURAS (por defecto /tmp/capturas).

const PrototypeWorld := preload("res://scripts/world/prototype_world.gd")
const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const SaveGame := preload("res://scripts/progress/save_game.gd")
const NACIONES := ["lunaria", "marevia", "zefirra", "tectara", "pirakar", "hielmark"]

var _dir := "/tmp/capturas"

func _initialize() -> void:
	var d := OS.get_environment("CAPTURAS")
	if d != "":
		_dir = d
	DirAccess.make_dir_recursive_absolute(_dir)
	_correr.call_deferred()

func _esperar(frames: int) -> void:
	for _i in frames:
		await process_frame

func _foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null:
		print("CAPTURA FALLIDA: ", nombre)
		return
	var ruta := "%s/%s.png" % [_dir, nombre]
	img.save_png(ruta)
	print("CAPTURA: ", ruta, " ", img.get_size())

func _correr() -> void:
	var gs := GraphicsSettings.new()
	gs.quality = "medium"
	for n in NACIONES:
		var save := SaveGame.new()
		save.nuevo("Prueba")
		save.data["nacion"] = n
		var mundo := PrototypeWorld.new()
		root.add_child(mundo)
		mundo.build(gs, save)
		await _esperar(40)
		await _foto("%s_1_juego" % n)
		# Vista general desde lo alto
		var cam := Camera3D.new()
		cam.fov = 70.0
		cam.far = 600.0
		root.add_child(cam)
		cam.global_position = Vector3(0.0, 45.0, 70.0)
		cam.look_at(Vector3(0.0, 2.0, -10.0))
		cam.current = true
		await _esperar(5)
		await _foto("%s_2_vista_general" % n)
		# Mirando al eclipse
		cam.global_position = mundo.player.global_position + Vector3(0.0, 2.0, 0.0)
		cam.look_at(mundo.player.global_position + Vector3(-38.0, 30.0, -95.0))
		await _esperar(5)
		await _foto("%s_3_cielo" % n)
		cam.queue_free()
		mundo.queue_free()
		await _esperar(3)
	print("CAPTURAS TERMINADAS")
	quit(0)
