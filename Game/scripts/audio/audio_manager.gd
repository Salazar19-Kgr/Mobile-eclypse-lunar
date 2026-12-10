extends Node
## Sonido del juego: efectos, musica y voces de los personajes.
## Voces: si existe res://voces/<personaje>/<linea>_<n>.ogg (llega en un paquete descargable) se reproduce;
## si no, solo las lineas importantes se dicen con la voz del sistema en espanol.

const SoundSynth := preload("res://scripts/audio/sound_synth.gd")
const NOMBRES := ["golpe", "tajo", "habilidad", "gran_poder", "reaccion", "nivel", "dano", "cambio", "muerte", "ui"]
const PROBABILIDAD := {"ataque": 0.12, "habilidad": 0.5, "gran_poder": 1.0, "dano": 0.15, "cae": 1.0, "victoria": 1.0, "cambio": 0.5, "nivel": 1.0}
const TTS_LINEAS := ["gran_poder", "cae", "victoria", "nivel"]
const TONO := {"portador": 1.0, "selenia_vael": 1.25, "orsolo_marek": 0.8, "aldara_quinn": 1.15, "brogan_tull": 0.7, "iskra_dorrel": 1.1, "vesna_holt": 1.2, "mirel_zandra": 1.2, "taro_quill": 0.95, "nesta_frey": 1.05}

var volumen_sfx_db := 0.0
var volumen_musica_db := -10.0
var voz_activada := true
var voz_sistema := true

var _sfx := {}
var _pool: Array = []
var _musica: AudioStreamPlayer
var _voz_player: AudioStreamPlayer
var _voces := {}
var _tts_id := ""
var _voz_libre_ms := 0

func _ready() -> void:
	for n in NOMBRES:
		_sfx[n] = SoundSynth.crear(n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_voz_player = AudioStreamPlayer.new()
	add_child(_voz_player)
	_musica = AudioStreamPlayer.new()
	add_child(_musica)
	var texto := FileAccess.get_file_as_string("res://data/audio/voces_es.json")
	var d = JSON.parse_string(texto)
	if typeof(d) == TYPE_DICTIONARY:
		_voces = d.get("personajes", {})
	var vs := DisplayServer.tts_get_voices_for_language("es")
	if not vs.is_empty():
		_tts_id = vs[0]

func play(nombre: String, extra_db: float = 0.0) -> void:
	if not _sfx.has(nombre):
		return
	var jugador: AudioStreamPlayer = _pool[0]
	for p in _pool:
		if not p.playing:
			jugador = p
			break
	jugador.stream = _sfx[nombre]
	jugador.volume_db = volumen_sfx_db + extra_db
	jugador.pitch_scale = 1.0 + randf_range(-0.05, 0.05)
	jugador.play()

func musica() -> void:
	if _musica.playing:
		return
	_musica.stream = SoundSynth.musica_lunaria()
	_musica.volume_db = volumen_musica_db
	_musica.play()

func voz(personaje: String, linea: String) -> void:
	if not voz_activada:
		return
	var ahora := Time.get_ticks_msec()
	if ahora < _voz_libre_ms and linea != "gran_poder":
		return
	if randf() > float(PROBABILIDAD.get(linea, 0.3)):
		return
	var lineas: Array = _voces.get(personaje, {}).get(linea, [])
	if lineas.is_empty():
		return
	var i := randi() % lineas.size()
	var ruta := "res://voces/%s/%s_%d.ogg" % [personaje, linea, i]
	if ResourceLoader.exists(ruta):
		_voz_player.stream = load(ruta)
		_voz_player.play()
		_voz_libre_ms = ahora + 1500
	elif voz_sistema and _tts_id != "" and linea in TTS_LINEAS:
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(str(lineas[i]), _tts_id, 90, float(TONO.get(personaje, 1.0)), 1.0)
		_voz_libre_ms = ahora + 2500
