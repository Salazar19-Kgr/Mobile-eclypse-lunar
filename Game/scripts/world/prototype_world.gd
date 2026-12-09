extends Node3D
## Mundo de prueba jugable de Lunaria (provisional): terreno, cielo, agua, arboles, jugador, camara, controles y Lumi.
## Todo se construye por codigo para poder cambiarlo sin editar escenas a mano. Respeta la calidad grafica elegida.

const Toon := preload("res://shaders/toon.gdshader")
const QualityProfile := preload("res://scripts/settings/quality_profile.gd")
const PlayerScript := preload("res://scripts/player/player.gd")
const CameraRig := preload("res://scripts/player/camera_rig.gd")
const TouchControls := preload("res://scripts/ui/touch_controls.gd")
const LumiCompanion := preload("res://scripts/lumi/lumi_companion.gd")
const PlayerCombat := preload("res://scripts/combat/player_combat.gd")
const EnemyScript := preload("res://scripts/combat/enemy.gd")
const CombatHud := preload("res://scripts/ui/combat_hud.gd")

const GRID := 96
const CELL := 2.0

var player: CharacterBody3D
var companion: Node3D
var camera_rig: Node3D
var combate: Node
var hud: CanvasLayer
var _noise := FastNoiseLite.new()

func build(gs) -> void:
	var perfil := QualityProfile.for_quality(gs.quality)
	_noise.seed = 7
	_noise.frequency = 0.012
	get_viewport().msaa_3d = perfil["msaa"]
	_environment(perfil)
	_terrain()
	_water()
	_trees(int(perfil["trees"]))
	_player()
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	var controls: Control = TouchControls.new()
	ui_layer.add_child(controls)
	camera_rig = CameraRig.new()
	add_child(camera_rig)
	camera_rig.setup(player, controls, float(perfil["far"]))
	player.controls = controls
	player.camera_rig = camera_rig
	_companion()
	_combate(perfil)

func height_at(x: float, z: float) -> float:
	var d := Vector2(x, z).length()
	return _noise.get_noise_2d(x, z) * 14.0 * smoothstep(10.0, 40.0, d)

func _toon(color: Color, emission := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Toon
	m.set_shader_parameter("tint", color)
	m.set_shader_parameter("emission_boost", emission)
	return m

func _environment(perfil: Dictionary) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = Color("2a5db8")
	mat.sky_horizon_color = Color("a9d4ff")
	mat.ground_horizon_color = Color("a9d4ff")
	sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color("bfdcff")
	env.fog_density = 0.004
	env.glow_enabled = bool(perfil["glow"])
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	sun.shadow_enabled = bool(perfil["shadows"])
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)

func _terrain() -> void:
	var half := GRID * CELL * 0.5
	var heights := PackedFloat32Array()
	heights.resize((GRID + 1) * (GRID + 1))
	for z in GRID + 1:
		for x in GRID + 1:
			heights[z * (GRID + 1) + x] = height_at(x * CELL - half, z * CELL - half)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for z in GRID:
		for x in GRID:
			var corners := [[x, z], [x + 1, z], [x, z + 1], [x + 1, z + 1]]
			var v: Array = []
			for c in corners:
				var h: float = heights[c[1] * (GRID + 1) + c[0]]
				v.append([Vector3(c[0] * CELL - half, h, c[1] * CELL - half), _color_for(h)])
			for idx in [0, 1, 2, 1, 3, 2]:
				st.set_color(v[idx][1])
				st.add_vertex(v[idx][0])
	st.generate_normals()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _toon(Color.WHITE)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	cs.shape = mesh.create_trimesh_shape()
	body.add_child(cs)
	add_child(body)

func _color_for(h: float) -> Color:
	if h < -1.2:
		return Color(0.86, 0.78, 0.55)
	if h > 6.0:
		return Color(0.58, 0.6, 0.66)
	return Color(0.34, 0.66, 0.30).lerp(Color(0.5, 0.75, 0.36), clampf(h / 6.0, 0.0, 1.0))

func _water() -> void:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(600, 600)
	mi.mesh = plane
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.25, 0.6, 0.95, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.2
	mi.material_override = m
	mi.position.y = -2.2
	add_child(mi)

func _trees(count: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.15
	trunk.bottom_radius = 0.22
	trunk.height = 1.6
	trunk.material = _toon(Color(0.45, 0.3, 0.2))
	var crown := SphereMesh.new()
	crown.radius = 1.1
	crown.height = 2.2
	crown.material = _toon(Color(0.2, 0.55, 0.28))
	var mm_trunk := MultiMesh.new()
	var mm_crown := MultiMesh.new()
	for mm in [mm_trunk, mm_crown]:
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.instance_count = count
	mm_trunk.mesh = trunk
	mm_crown.mesh = crown
	var half := GRID * CELL * 0.5 - 6.0
	for i in count:
		var x := rng.randf_range(-half, half)
		var z := rng.randf_range(-half, half)
		var h := height_at(x, z)
		if h < -1.0 or h > 6.0 or Vector2(x, z).length() < 8.0:
			x = 9999.0
			h = -500.0
		var s := rng.randf_range(0.8, 1.4)
		var basis := Basis().scaled(Vector3(s, s, s))
		mm_trunk.set_instance_transform(i, Transform3D(basis, Vector3(x, h + 0.8 * s, z)))
		mm_crown.set_instance_transform(i, Transform3D(basis, Vector3(x, h + 2.4 * s, z)))
	for mm in [mm_trunk, mm_crown]:
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		add_child(inst)

func _player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PlayerScript)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.4
	cs.shape = cap
	cs.position.y = 0.7
	player.add_child(cs)
	var body := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.3
	bm.height = 1.1
	body.mesh = bm
	body.material_override = _toon(Color(0.95, 0.97, 1.0))
	body.position.y = 0.55
	player.add_child(body)
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.24
	hm.height = 0.48
	head.mesh = hm
	head.material_override = _toon(Color(1.0, 0.86, 0.78))
	head.position.y = 1.32
	player.add_child(head)
	var nose := MeshInstance3D.new()
	var nm := SphereMesh.new()
	nm.radius = 0.06
	nm.height = 0.12
	nose.mesh = nm
	nose.material_override = _toon(Color(0.1, 0.2, 0.6))
	nose.position = Vector3(0.0, 1.32, 0.22)
	player.add_child(nose)
	player.position = Vector3(0.0, height_at(0.0, 0.0) + 1.0, 0.0)
	add_child(player)

## Lumi provisional: una luz flotante con un aro dorado, hasta tener su arte por capas (ver Documentation/LUMI.md).
func _companion() -> void:
	companion = Node3D.new()
	companion.set_script(LumiCompanion)
	var visual := Node3D.new()
	visual.name = "Visual"
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	orb.mesh = sm
	orb.material_override = _toon(Color(0.75, 0.92, 1.0), 2.0)
	visual.add_child(orb)
	var halo := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.22
	tm.outer_radius = 0.27
	halo.mesh = tm
	halo.material_override = _toon(Color(1.0, 0.83, 0.42), 2.0)
	halo.position.y = 0.28
	halo.rotation_degrees.x = 80.0
	visual.add_child(halo)
	companion.add_child(visual)
	companion.position = player.position + Vector3(1.0, 2.0, 0.0)
	add_child(companion)
	companion.target_path = player.get_path()

func _leer_json(ruta: String) -> Dictionary:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

## Combate de prueba: interfaz, jugador con sus ataques y unos enemigos de Lunaria repartidos por el claro.
func _combate(perfil: Dictionary) -> void:
	var cfg := _leer_json("res://data/combate.json")
	var pjs := _leer_json("res://data/personajes.json")
	var ens := _leer_json("res://data/enemigos.json")
	if cfg.is_empty() or pjs.is_empty() or ens.is_empty():
		push_warning("Faltan datos de combate")
		return
	var pj: Dictionary = {}
	for p in pjs["personajes"]:
		if p["id"] == "portador":
			pj = p
	hud = CombatHud.new()
	add_child(hud)
	combate = PlayerCombat.new()
	add_child(combate)
	combate.setup(player, pj, cfg, self, camera_rig, perfil)
	player.combate = combate
	hud.atacar.connect(combate.atacar)
	hud.habilidad.connect(combate.habilidad)
	hud.gran_poder.connect(combate.gran_poder)
	hud.saltar.connect(player.jump)
	combate.vida_cambiada.connect(hud.set_vida)
	combate.energia_cambiada.connect(hud.set_energia)
	combate.habilidad_enfriando.connect(hud.set_enfriamiento)
	combate.botin.connect(hud.set_botin)
	combate.mensaje.connect(hud.mostrar)
	hud.set_vida(combate.stats.vida, combate.stats.vida_max)
	hud.set_energia(0.0, combate.stats.energia_max)
	var lista: Array = []
	for e in ens["enemigos"]:
		if e["nacion"] == "lunaria" and not e.get("jefe", false):
			lista.append(e)
	for i in 6:
		var def: Dictionary = lista[i % lista.size()]
		var ang := TAU * float(i) / 6.0 + 0.4
		var r := 14.0 + 2.0 * float(i % 3)
		var x := cos(ang) * r
		var z := sin(ang) * r
		var en := CharacterBody3D.new()
		en.set_script(EnemyScript)
		add_child(en)
		var col := Color(str(cfg["elementos"][def["elemento"]]["color"]))
		en.configurar(def, player, col, cfg["reacciones"])
		en.global_position = Vector3(x, height_at(x, z) + 1.0, z)
		combate.registrar_enemigo(en)
