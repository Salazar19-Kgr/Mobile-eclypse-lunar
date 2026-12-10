extends RefCounted
## Sonidos y musica provisionales sintetizados por codigo (sin archivos). Sirven para que el juego suene desde ya;
## los sonidos y la musica finales se descargan como paquete y los sustituyen (ver Documentation/AUDIO.md).

const RATE := 22050

static func _ruido() -> float:
	return randf() * 2.0 - 1.0

static func _buf(dur: float, rate: int = RATE) -> PackedFloat32Array:
	var a := PackedFloat32Array()
	a.resize(int(dur * float(rate)))
	return a

static func _wav(s: PackedFloat32Array, rate: int = RATE, bucle: bool = false) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	var b := PackedByteArray()
	b.resize(s.size() * 2)
	for i in s.size():
		b.encode_s16(i * 2, int(clampf(s[i], -1.0, 1.0) * 30000.0))
	w.data = b
	if bucle:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = s.size()
	return w

static func crear(nombre: String) -> AudioStreamWAV:
	match nombre:
		"golpe":
			return _golpe()
		"tajo":
			return _tajo()
		"habilidad":
			return _habilidad()
		"gran_poder":
			return _gran_poder()
		"reaccion":
			return _reaccion()
		"nivel":
			return _nivel()
		"dano":
			return _dano()
		"cambio":
			return _cambio()
		"muerte":
			return _muerte()
		_:
			return _ui()

static func _golpe() -> AudioStreamWAV:
	var s := _buf(0.14)
	for i in s.size():
		var t := float(i) / RATE
		s[i] = _ruido() * exp(-t * 45.0) * 0.7 + sin(TAU * 170.0 * t) * exp(-t * 30.0) * 0.6
	return _wav(s)

static func _tajo() -> AudioStreamWAV:
	var dur := 0.2
	var s := _buf(dur)
	var y := 0.0
	for i in s.size():
		var t := float(i) / RATE
		y += lerpf(0.05, 0.6, t / dur) * (_ruido() - y)
		s[i] = y * sin(PI * t / dur) * 1.6
	return _wav(s)

static func _habilidad() -> AudioStreamWAV:
	var dur := 0.55
	var s := _buf(dur)
	var ph := 0.0
	var y := 0.0
	for i in s.size():
		var t := float(i) / RATE
		ph += TAU * 220.0 * pow(4.0, t / dur) / RATE
		y += 0.2 * (_ruido() - y)
		s[i] = (sin(ph) * 0.5 + y * 0.35) * pow(sin(PI * t / dur), 0.7)
	return _wav(s)

static func _gran_poder() -> AudioStreamWAV:
	var dur := 1.6
	var s := _buf(dur)
	var ph := 0.0
	var y := 0.0
	var brillos := [880.0, 1320.0, 1760.0, 2640.0]
	for i in s.size():
		var t := float(i) / RATE
		ph += TAU * (70.0 * exp(-t * 1.2) + 30.0) / RATE
		var v := sin(ph) * exp(-t * 2.2) * 0.9
		y += 0.05 * (_ruido() - y)
		if t < 0.6:
			v += y * 3.0 * t
		var env := smoothstep(0.2, 0.6, t) * (exp(-(t - 0.6) * 2.5) if t > 0.6 else 1.0)
		for f in brillos:
			v += sin(TAU * f * t + sin(t * 12.0) * 0.5) * env * 0.07
		s[i] = v
	return _wav(s)

static func _reaccion() -> AudioStreamWAV:
	var s := _buf(0.6)
	for i in s.size():
		var t := float(i) / RATE
		var v := sin(TAU * 1046.5 * t) * exp(-t * 7.0)
		if t > 0.09:
			v += sin(TAU * 1568.0 * (t - 0.09)) * exp(-(t - 0.09) * 7.0)
		s[i] = v * 0.4
	return _wav(s)

static func _nivel() -> AudioStreamWAV:
	var notas := [523.25, 659.25, 783.99, 1046.5]
	var s := _buf(0.8)
	for i in s.size():
		var t := float(i) / RATE
		var v := 0.0
		for k in notas.size():
			var tn: float = t - 0.12 * k
			if tn >= 0.0:
				v += sin(TAU * notas[k] * tn) * exp(-tn * 6.0)
		s[i] = v * 0.3
	return _wav(s)

static func _dano() -> AudioStreamWAV:
	var s := _buf(0.22)
	for i in s.size():
		var t := float(i) / RATE
		s[i] = sin(TAU * 110.0 * t) * exp(-t * 14.0) * 0.8 + _ruido() * exp(-t * 60.0) * 0.4
	return _wav(s)

static func _cambio() -> AudioStreamWAV:
	var dur := 0.18
	var s := _buf(dur)
	var ph := 0.0
	for i in s.size():
		var t := float(i) / RATE
		ph += TAU * lerpf(660.0, 990.0, t / dur) / RATE
		s[i] = sin(ph) * sin(PI * t / dur) * 0.4
	return _wav(s)

static func _muerte() -> AudioStreamWAV:
	var dur := 0.4
	var s := _buf(dur)
	var y := 0.0
	var ph := 0.0
	for i in s.size():
		var t := float(i) / RATE
		y += lerpf(0.6, 0.05, t / dur) * (_ruido() - y)
		ph += TAU * lerpf(300.0, 80.0, t / dur) / RATE
		s[i] = y * exp(-t * 8.0) * 0.9 + sin(ph) * exp(-t * 10.0) * 0.4
	return _wav(s)

static func _ui() -> AudioStreamWAV:
	var s := _buf(0.08)
	for i in s.size():
		var t := float(i) / RATE
		s[i] = sin(TAU * 880.0 * t) * exp(-t * 40.0) * 0.4
	return _wav(s)

## Musica de Lunaria: acordes suaves y notas sueltas, en bucle (12 s). Provisional.
static func musica_lunaria() -> AudioStreamWAV:
	var rate := 8000
	var dur := 12.0
	var s := _buf(dur, rate)
	var acordes := [[110.0, 130.81, 164.81], [87.31, 110.0, 130.81], [130.81, 164.81, 196.0]]
	for i in s.size():
		var t := float(i) / rate
		var idx := int(t / 4.0) % 3
		var tc := fmod(t, 4.0)
		var env := pow(sin(PI * tc / 4.0), 0.5)
		var v := 0.0
		for f in acordes[idx]:
			v += sin(TAU * f * t) + sin(TAU * f * 2.0 * t) * 0.3
		v *= 0.06 * env
		var tp := fmod(t, 0.75)
		var nota: float = acordes[idx][int(t / 0.75) % 3] * 4.0
		v += sin(TAU * nota * tp) * exp(-tp * 5.0) * 0.05
		s[i] = v
	return _wav(s, rate, true)
