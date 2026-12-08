extends RefCounted
## Ajustes graficos. Por defecto: calidad baja y 30 FPS (pensado para moviles).
## Regla de diseno: subir la calidad exige reiniciar el juego; bajarla se aplica al instante.

const QUALITIES := ["low", "medium", "high"]
const FPS_OPTIONS := [30, 45, 60]
const SAVE_PATH := "user://graphics.cfg"

var quality: String = "low"
var fps_limit: int = 30

func quality_rank(q: String) -> int:
	return QUALITIES.find(q)

## Devuelve true si cambiar a `new_quality` obliga a reiniciar (solo al subir).
func requires_restart(new_quality: String) -> bool:
	return quality_rank(new_quality) > quality_rank(quality)

## Cambia la calidad. Devuelve {"ok": bool, "restart": bool}.
func set_quality(new_quality: String) -> Dictionary:
	if quality_rank(new_quality) < 0:
		return {"ok": false, "restart": false}
	var restart := requires_restart(new_quality)
	quality = new_quality
	return {"ok": true, "restart": restart}

func set_fps(value: int) -> bool:
	if not FPS_OPTIONS.has(value):
		return false
	fps_limit = value
	return true

func save_to_disk(path: String = SAVE_PATH) -> int:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "quality", quality)
	cfg.set_value("graphics", "fps_limit", fps_limit)
	return cfg.save(path)

func load_from_disk(path: String = SAVE_PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	var q := str(cfg.get_value("graphics", "quality", "low"))
	var f := int(cfg.get_value("graphics", "fps_limit", 30))
	quality = q if quality_rank(q) >= 0 else "low"
	fps_limit = f if FPS_OPTIONS.has(f) else 30
