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
const EnemySpawner := preload("res://scripts/combat/enemy_spawner.gd")
const SaveGame := preload("res://scripts/progress/save_game.gd")
const AudioManager := preload("res://scripts/audio/audio_manager.gd")

const GRID := 96
const CELL := 2.0

var player: CharacterBody3D
var companion: Node3D
var camera_rig: Node3D
var combate: Node
var hud: CanvasLayer
var audio: Node
var guardado
var tema := {}
var nacion := "lunaria"

signal viajar(nacion_id)
var _noise := FastNoiseLite.new()

func build(gs, save = null) -> void:
	guardado = save
	if guardado == null:
		guardado = SaveGame.new()
		guardado.nuevo("Portador")
	var perfil := QualityProfile.for_quality(gs.quality)
	nacion = str(guardado.data.get("nacion", "lunaria"))
	var datos := _leer_json("res://data/progresion.json")
	if datos.has("naciones") and datos["naciones"].has(nacion):
		tema = datos["naciones"][nacion].get("tema", {})
	_noise.seed = int(tema.get("semilla", 7))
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

func _tc(k: String, por_defecto: String) -> Color:
	return Color(str(tema.get(k, por_defecto)))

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
	mat.sky_top_color = _tc("cielo_alto", "#2a5db8")
	mat.sky_horizon_color = _tc("horizonte", "#a9d4ff")
	mat.ground_horizon_color = _tc("horizonte", "#a9d4ff")
	sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = _tc("niebla", "#bfdcff")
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
		return _tc("arena", "#dbc78c")
	if h > 6.0:
		return _tc("roca", "#949ba8")
	return _tc("bajo", "#57a84d").lerp(_tc("alto", "#80bf5c"), clampf(h / 6.0, 0.0, 1.0))

func _water() -> void:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(600, 600)
	mi.mesh = plane
	var m := StandardMaterial3D.new()
	var ca := _tc("agua", "#40a0f2")
	m.albedo_color = Color(ca.r, ca.g, ca.b, 0.55)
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
	trunk.material = _toon(_tc("troncos", "#734d33"))
	var crown := SphereMesh.new()
	crown.radius = 1.1
	crown.height = 2.2
	crown.material = _toon(_tc("hojas", "#338f47"))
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
	var prog := _leer_json("res://data/progresion.json")
	if prog.is_empty() or cfg.is_empty() or pjs.is_empty() or ens.is_empty():
		push_warning("Faltan datos de combate")
		return
	var party: Array = []
	for id in ["portador", "orsolo_marek", "iskra_dorrel", "aldara_quinn"]:
		for p in pjs["personajes"]:
			if p["id"] == id:
				var q: Dictionary = p.duplicate(true)
				if id == "portador":
					q["nombre"] = guardado.nombre()
				party.append(q)
	hud = CombatHud.new()
	add_child(hud)
	var nombres: Array = []
	var colores: Array = []
	for p in party:
		nombres.append(p["nombre"])
		colores.append(Color(str(cfg["elementos"][p["elemento"]]["color"])))
	hud.crear_equipo(nombres, colores)
	combate = PlayerCombat.new()
	add_child(combate)
	player.combate = combate
	hud.atacar.connect(combate.atacar)
	hud.habilidad.connect(combate.habilidad)
	hud.gran_poder.connect(combate.gran_poder)
	hud.saltar.connect(player.jump)
	hud.cambiar.connect(combate.cambiar)
	var lista_naciones: Array = []
	var nj := _leer_json("res://data/naciones.json")
	for n in nj.get("naciones", []):
		lista_naciones.append({"id": n["id"], "nombre": n["nombre"], "nivel_min": int(prog["naciones"][n["id"]]["nivel_min"])})
	hud.crear_viaje(lista_naciones, nacion)
	hud.viajar.connect(func(id: String) -> void: viajar.emit(id))
	combate.progreso_cambiado.connect(func(_a, _b, _c, _d, _e, _f, _g) -> void: hud.set_nivel_prom(combate.nivel_promedio()))
	combate.vida_cambiada.connect(hud.set_vida)
	combate.energia_cambiada.connect(hud.set_energia)
	combate.habilidad_enfriando.connect(hud.set_enfriamiento)
	combate.miembro_estado.connect(hud.set_miembro)
	combate.equipo_cambiado.connect(hud.marcar_activo)
	combate.botin.connect(hud.set_botin)
	combate.mensaje.connect(hud.mostrar)
	hud.ascender.connect(combate.ascender)
	hud.libros.connect(combate.usar_libros)
	combate.progreso_cambiado.connect(hud.set_progreso)
	audio = AudioManager.new()
	add_child(audio)
	combate.audio = audio
	combate.setup(player, party, cfg, self, camera_rig, perfil, prog, guardado)
	audio.musica.call_deferred()
	var spawner := EnemySpawner.new()
	add_child(spawner)
	spawner.setup(self, player, combate, cfg, ens["enemigos"], prog, guardado, nacion)
