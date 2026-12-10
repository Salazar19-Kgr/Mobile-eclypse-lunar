extends Node3D
## Modelo provisional de personaje hecho por codigo (cuerpo, cabeza, pelo, brazos, piernas y arma) con animaciones propias:
## reposo, correr, ataque (3 variantes), habilidad, gran poder y golpe recibido. Se sustituira por modelos 3D reales
## (ver Documentation/ARTE_Y_ANIMACION.md); la interfaz play()/velocidad se mantiene para el cambio.

const Toon := preload("res://shaders/toon.gdshader")

const PELOS := {
	"portador": Color(0.12, 0.13, 0.2), "selenia_vael": Color(0.85, 0.88, 0.95), "orsolo_marek": Color(0.4, 0.27, 0.18),
	"aldara_quinn": Color(0.2, 0.55, 0.5), "brogan_tull": Color(0.25, 0.17, 0.12), "iskra_dorrel": Color(0.75, 0.2, 0.12),
	"vesna_holt": Color(0.8, 0.9, 1.0),
	"mirel_zandra": Color(0.79, 0.48, 0.23), "taro_quill": Color(0.91, 0.82, 0.48), "nesta_frey": Color(0.48, 0.72, 0.91)}
const PIEL := Color(1.0, 0.86, 0.78)

var velocidad := 0.0
var _p := {}
var _cuerpo: Node3D
var _t := 0.0
var _estado := "idle"
var _dur := 1.0
var _et := 0.0
var _var := 0

func _mat(c: Color, emision := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Toon
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("emission_boost", emision)
	return m

func _pieza(padre: Node3D, mesh: Mesh, c: Color, pos: Vector3, emision := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c, emision)
	mi.position = pos
	padre.add_child(mi)
	return mi

func _capsula(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c

func _esfera(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	return s

func _pivote(nombre: String, padre: Node3D, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	padre.add_child(n)
	_p[nombre] = n
	return n

func construir(id: String, color: Color, arma: String) -> void:
	var ropa := color.darkened(0.35)
	var pelo: Color = PELOS.get(id, Color(0.3, 0.2, 0.15))
	_cuerpo = Node3D.new()
	_cuerpo.position.y = 0.95
	add_child(_cuerpo)
	var torso := _pivote("torso", _cuerpo, Vector3(0, 0.1, 0))
	_pieza(torso, _capsula(0.2, 0.62), ropa, Vector3(0, 0.3, 0))
	var cinto := BoxMesh.new()
	cinto.size = Vector3(0.44, 0.07, 0.3)
	_pieza(torso, cinto, color, Vector3(0, 0.02, 0), 0.6)
	_pieza(torso, _esfera(0.2), PIEL, Vector3(0, 0.82, 0))
	var cabello := _pieza(torso, _esfera(0.23), pelo, Vector3(0, 0.87, -0.03))
	cabello.scale = Vector3(1.0, 0.85, 1.0)
	var coleta := BoxMesh.new()
	coleta.size = Vector3(0.28, 0.4, 0.12)
	_pieza(torso, coleta, pelo, Vector3(0, 0.68, -0.2))
	for lado in [-1.0, 1.0]:
		_pieza(torso, _esfera(0.035), color.lightened(0.5), Vector3(0.08 * lado, 0.82, 0.18), 2.0)
	var brazo_d := _pivote("brazo_d", torso, Vector3(0.27, 0.56, 0))
	var brazo_i := _pivote("brazo_i", torso, Vector3(-0.27, 0.56, 0))
	for b in [brazo_d, brazo_i]:
		_pieza(b, _capsula(0.065, 0.5), ropa, Vector3(0, -0.22, 0))
		_pieza(b, _esfera(0.07), PIEL, Vector3(0, -0.5, 0))
	var pierna_d := _pivote("pierna_d", _cuerpo, Vector3(0.1, 0.0, 0))
	var pierna_i := _pivote("pierna_i", _cuerpo, Vector3(-0.1, 0.0, 0))
	for l in [pierna_d, pierna_i]:
		_pieza(l, _capsula(0.085, 0.82), ropa.darkened(0.2), Vector3(0, -0.42, 0))
		_pieza(l, _esfera(0.1), pelo.darkened(0.3), Vector3(0, -0.88, 0.05))
	_arma(arma, brazo_d, color)

func _arma(tipo: String, mano: Node3D, color: Color) -> void:
	var punto := Vector3(0, -0.5, 0)
	match tipo:
		"spear":
			var cil := CylinderMesh.new()
			cil.top_radius = 0.02
			cil.bottom_radius = 0.02
			cil.height = 1.9
			_pieza(mano, cil, Color(0.5, 0.35, 0.25), punto + Vector3(0, -0.2, 0))
			var punta := CylinderMesh.new()
			punta.top_radius = 0.0
			punta.bottom_radius = 0.06
			punta.height = 0.3
			_pieza(mano, punta, color.lightened(0.4), punto + Vector3(0, -1.3, 0), 1.0)
		"bow":
			var arco := TorusMesh.new()
			arco.inner_radius = 0.36
			arco.outer_radius = 0.4
			var a := _pieza(mano, arco, color, punto + Vector3(0, 0, 0.1), 0.8)
			a.rotation_degrees = Vector3(0, 90, 0)
			a.scale = Vector3(1.0, 1.0, 0.4)
		"catalyst":
			var orbe := _pieza(mano, _esfera(0.11), color.lightened(0.3), punto + Vector3(0, -0.2, 0.1), 2.5)
			var aro := TorusMesh.new()
			aro.inner_radius = 0.15
			aro.outer_radius = 0.17
			var r := _pieza(orbe, aro, Color(1.0, 0.85, 0.45), Vector3.ZERO, 1.5)
			r.rotation_degrees.x = 70.0
		_:
			var hoja := BoxMesh.new()
			hoja.size = Vector3(0.07, 0.95, 0.02)
			_pieza(mano, hoja, Color(0.9, 0.93, 1.0), punto + Vector3(0, -0.55, 0), 0.5)
			var guarda := BoxMesh.new()
			guarda.size = Vector3(0.24, 0.05, 0.05)
			_pieza(mano, guarda, Color(1.0, 0.83, 0.42), punto + Vector3(0, -0.08, 0), 1.0)

## Estados: ataque (variante 0, 1 o 2), habilidad, gran_poder, dano.
func play(estado: String, variante := 0) -> void:
	_estado = estado
	_var = variante
	_et = 0.0
	match estado:
		"ataque":
			_dur = 0.55 if variante % 3 == 2 else 0.4
		"habilidad":
			_dur = 0.8
		"gran_poder":
			_dur = 1.7
		"dano":
			_dur = 0.3
		_:
			_estado = "idle"

func _process(delta: float) -> void:
	if _cuerpo == null:
		return
	_t += delta
	var par := get_parent() as CharacterBody3D
	if par != null:
		velocidad = Vector2(par.velocity.x, par.velocity.z).length()
	if _estado != "idle":
		_et += delta
		if _et >= _dur:
			_estado = "idle"
	var p := clampf(_et / _dur, 0.0, 1.0) if _estado != "idle" else 0.0
	var t := {"brazo_d": Vector3(0, 0, -0.12), "brazo_i": Vector3(0, 0, 0.12),
		"pierna_d": Vector3.ZERO, "pierna_i": Vector3.ZERO, "torso": Vector3.ZERO}
	var y := 0.95
	match _estado:
		"idle":
			if velocidad > 0.6:
				var w := sin(_t * 11.0) * 0.9 * clampf(velocidad / 5.5, 0.3, 1.0)
				t["pierna_d"] = Vector3(w, 0, 0)
				t["pierna_i"] = Vector3(-w, 0, 0)
				t["brazo_d"] = Vector3(-w * 0.9, 0, -0.12)
				t["brazo_i"] = Vector3(w * 0.9, 0, 0.12)
				t["torso"] = Vector3(0.12, 0, 0)
				y += absf(sin(_t * 11.0)) * 0.06
			else:
				var s := sin(_t * 2.0)
				t["brazo_d"] = Vector3(0.06 * s, 0, -0.12)
				t["brazo_i"] = Vector3(-0.06 * s, 0, 0.12)
				y += 0.01 * s
		"ataque":
			var sw := smoothstep(0.15, 0.55, p)
			var lado := -1.0 if _var % 2 == 0 else 1.0
			t["brazo_d"] = Vector3(lerpf(-2.6, -0.3, sw), 0, -0.2 + lado * 0.6 * (1.0 - sw))
			t["torso"] = Vector3(0, lerpf(-lado * 0.5, lado * 0.5, sw), 0)
			t["pierna_d"] = Vector3(-0.3 * sw, 0, 0)
			t["pierna_i"] = Vector3(0.3 * sw, 0, 0)
			if _var % 3 == 2:
				y += sin(p * PI) * 0.25
		"habilidad":
			var subir := smoothstep(0.0, 0.45, p)
			var golpe := smoothstep(0.5, 0.75, p)
			var x := lerpf(lerpf(0.0, -3.0, subir), -0.4, golpe)
			t["brazo_d"] = Vector3(x, 0, -0.15)
			t["brazo_i"] = Vector3(x, 0, 0.15)
			t["torso"] = Vector3(0.35 * golpe, 0, 0)
			y -= 0.25 * golpe * (1.0 - smoothstep(0.75, 1.0, p))
		"gran_poder":
			t["brazo_d"] = Vector3(-2.9, 0, -1.0)
			t["brazo_i"] = Vector3(-2.9, 0, 1.0)
			t["torso"] = Vector3(-0.15, sin(_t * 4.0) * 0.4, 0)
			y += 0.5 * sin(clampf(p * 3.0, 0.0, 1.0) * PI * 0.5) + 0.08 * sin(_t * 6.0)
		"dano":
			t["torso"] = Vector3(-0.5 * (1.0 - p), 0, 0)
			y -= 0.05
	var k := 1.0 - exp(-18.0 * delta)
	for n in t:
		_p[n].rotation = _p[n].rotation.lerp(t[n], k)
	_cuerpo.position.y = lerpf(_cuerpo.position.y, y, k)
