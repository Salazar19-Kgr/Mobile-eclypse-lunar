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
const QuestManager := preload("res://scripts/progress/quest_manager.gd")
const MenuScreen := preload("res://scripts/ui/menu_screen.gd")
const EnemySpawner := preload("res://scripts/combat/enemy_spawner.gd")
const SaveGame := preload("res://scripts/progress/save_game.gd")
const AudioManager := preload("res://scripts/audio/audio_manager.gd")

const TerrainStyles := preload("res://scripts/world/terrain_styles.gd")
const EclipseShader := preload("res://shaders/eclipse.gdshader")
const AuroraShader := preload("res://shaders/aurora.gdshader")

const GRID := 96
const CELL := 2.0

var player: CharacterBody3D
var companion: Node3D
var camera_rig: Node3D
var combate: Node
var hud: CanvasLayer
var quests
var _menu
var _pjs_lista: Array = []
var audio: Node
var guardado
var tema := {}
var nacion := "lunaria"
var estilo := "pradera"
var cielo: Node3D

signal viajar(nacion_id)
var _noise := FastNoiseLite.new()
var _n2: FastNoiseLite
var _n3: FastNoiseLite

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
	estilo = str(tema.get("estilo", "pradera"))
	var semilla := int(tema.get("semilla", 7))
	_noise = TerrainStyles.ruido(semilla, 0.012)
	_n2 = TerrainStyles.ruido(semilla + 1, 0.035)
	_n3 = TerrainStyles.ruido(semilla + 2, 0.02)
	get_viewport().msaa_3d = perfil["msaa"]
	_environment(perfil)
	_terrain()
	_water()
	_props(perfil)
	_player()
	_decor(perfil)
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
	return TerrainStyles.altura(estilo, x, z, _noise, _n2, _n3)

func _mascara(x: float, z: float) -> float:
	return TerrainStyles.mascara(x, z, _noise, _n2)

## Sitio donde se pueden poner enemigos y adornos (suelo firme, ni agua ni vacio ni cumbres imposibles).
func punto_valido(x: float, z: float) -> bool:
	var h := height_at(x, z)
	if h < -1.0:
		return false
	match estilo:
		"islas_cielo":
			return _mascara(x, z) >= TerrainStyles.UMBRAL_ISLA + 0.06 and h < 14.0
		"mesetas":
			return h < 24.0
		"volcan":
			return h < 14.0
	return h < 8.0

func _process(_delta: float) -> void:
	if cielo != null and player != null:
		cielo.global_position = player.global_position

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
	# La niebla ya no tiñe el cielo (antes lo dejaba casi blanco) y el color se hace mas vivo.
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_light_color = _tc("niebla", "#bfdcff")
	env.fog_density = float(tema.get("niebla_densidad", 0.004)) * 0.7
	env.fog_sky_affect = 0.0
	env.glow_enabled = bool(perfil["glow"])
	env.glow_intensity = 0.35
	env.glow_hdr_threshold = 1.4
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.08
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sol: Dictionary = tema.get("sol", {})
	var rot: Array = sol.get("rot", [-50.0, -30.0, 0.0])
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(float(rot[0]), float(rot[1]), float(rot[2]))
	sun.light_color = Color(str(sol.get("color", "#ffffff")))
	sun.light_energy = float(sol.get("energia", 1.0)) * 0.9
	sun.shadow_enabled = bool(perfil["shadows"])
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)

func _terrain() -> void:
	var half := GRID * CELL * 0.5
	var islas := estilo == "islas_cielo"
	var heights := PackedFloat32Array()
	var masks := PackedFloat32Array()
	heights.resize((GRID + 1) * (GRID + 1))
	masks.resize((GRID + 1) * (GRID + 1))
	for z in GRID + 1:
		for x in GRID + 1:
			var wx := x * CELL - half
			var wz := z * CELL - half
			heights[z * (GRID + 1) + x] = height_at(wx, wz)
			if islas:
				masks[z * (GRID + 1) + x] = _mascara(wx, wz)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for z in GRID:
		for x in GRID:
			var corners := [[x, z], [x + 1, z], [x, z + 1], [x + 1, z + 1]]
			if islas:
				var fuera := false
				for c in corners:
					if masks[c[1] * (GRID + 1) + c[0]] < TerrainStyles.UMBRAL_ISLA:
						fuera = true
				if fuera:
					continue
			var v: Array = []
			var vb: Array = []
			for c in corners:
				var i: int = c[1] * (GRID + 1) + c[0]
				var h: float = heights[i]
				var px: float = c[0] * CELL - half
				var pz: float = c[1] * CELL - half
				v.append([Vector3(px, h, pz), _color_for(h, px, pz)])
				if islas:
					var grosor := 14.0 * smoothstep(TerrainStyles.UMBRAL_ISLA, TerrainStyles.UMBRAL_ISLA + 0.25, masks[i])
					vb.append([Vector3(px, h - grosor, pz), _tc("roca", "#949ba8").darkened(0.35)])
			for idx in [0, 1, 2, 1, 3, 2]:
				st.set_color(v[idx][1])
				st.add_vertex(v[idx][0])
			if islas:
				for idx in [0, 2, 1, 1, 2, 3]:
					st.set_color(vb[idx][1])
					st.add_vertex(vb[idx][0])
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

func _color_for(h: float, _x: float, _z: float) -> Color:
	var bajo := _tc("bajo", "#57a84d")
	var alto := _tc("alto", "#80bf5c")
	match estilo:
		"mesetas":
			var c := bajo.lerp(alto, clampf((h - 2.0) / 18.0, 0.0, 1.0))
			if int(floor((h - 2.0) / 3.2)) % 2 == 0:
				c = c.darkened(0.14)
			return c
		"volcan":
			if h < -0.5:
				return _tc("roca", "#2a2224")
			return _tc("roca", "#2a2224").lerp(alto, clampf((h - 4.0) / 16.0, 0.0, 1.0))
		"glaciar":
			if h < -1.0:
				return _tc("agua", "#a8dcf0")
			return bajo.lerp(alto, clampf((h + 6.0) / 16.0, 0.0, 1.0))
		"archipielago":
			if h < 0.4:
				return _tc("arena", "#efe3b8")
	if h < -1.2:
		return _tc("arena", "#dbc78c")
	if h > 6.0 and estilo == "pradera":
		return _tc("roca", "#949ba8")
	return bajo.lerp(alto, clampf(h / 6.0, 0.0, 1.0))

func _water() -> void:
	var tipo := str(tema.get("agua_tipo", "agua"))
	if tipo == "ninguna":
		return
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(600, 600)
	mi.mesh = plane
	var m := StandardMaterial3D.new()
	var ca := _tc("agua", "#40a0f2")
	match tipo:
		"lava":
			m.albedo_color = ca
			m.emission_enabled = true
			m.emission = ca
			m.emission_energy_multiplier = 2.2
			m.roughness = 0.5
			mi.position.y = -2.2
		"nubes":
			m.albedo_color = Color(ca.r, ca.g, ca.b, 0.9)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mi.position.y = -28.0
		_:
			m.albedo_color = Color(ca.r, ca.g, ca.b, 0.55)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.2
			mi.position.y = -2.2
	mi.material_override = m
	add_child(mi)

func _partes(forma: String, def: Dictionary) -> Array:
	var col := Color(str(def.get("color", "#ffffff")))
	var emi := float(def.get("emision", 0.0))
	var alto := float(def.get("alto", 3.0))
	var radio := float(def.get("radio", 0.6))
	match forma:
		"arbol":
			var tr := CylinderMesh.new()
			tr.top_radius = 0.15
			tr.bottom_radius = 0.22
			tr.height = 1.6
			tr.material = _toon(_tc("troncos", "#734d33"))
			var cr := SphereMesh.new()
			cr.radius = 1.1
			cr.height = 2.2
			cr.material = _toon(col, emi)
			return [{"mesh": tr, "y": 0.8}, {"mesh": cr, "y": 2.4}]
		"cono":
			var c := CylinderMesh.new()
			c.top_radius = 0.0
			c.bottom_radius = radio
			c.height = alto
			c.material = _toon(col, emi)
			return [{"mesh": c, "y": alto * 0.5}]
		"pilar":
			var p := CylinderMesh.new()
			p.top_radius = radio * 0.8
			p.bottom_radius = radio
			p.height = alto
			p.material = _toon(col, emi)
			return [{"mesh": p, "y": alto * 0.5}]
		"coral":
			var tallo := CylinderMesh.new()
			tallo.top_radius = 0.1
			tallo.bottom_radius = 0.14
			tallo.height = 1.6
			tallo.material = _toon(col.darkened(0.2), emi * 0.5)
			var bola := SphereMesh.new()
			bola.radius = 0.6
			bola.height = 1.2
			bola.material = _toon(col, emi)
			return [{"mesh": tallo, "y": 0.8}, {"mesh": bola, "y": 1.9}]
	var r := SphereMesh.new()
	r.radius = 1.0
	r.height = 2.0
	r.material = _toon(col, emi)
	return [{"mesh": r, "y": 0.3}]

## Adornos de la nacion (arboles, corales, pilares, cristales, rocas...) repartidos con MultiMesh. Se definen en progresion.json.
func _props(perfil: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(tema.get("semilla", 7)) * 3 + 1
	var factor := float(perfil["trees"]) / 130.0
	var half := GRID * CELL * 0.5 - 6.0
	for def in tema.get("props", []):
		var n := maxi(4, int(float(def["n"]) * factor))
		var forma := str(def["forma"])
		var partes := _partes(forma, def)
		var mms: Array = []
		for pt in partes:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.instance_count = n
			mm.mesh = pt["mesh"]
			mms.append(mm)
		var esc: Array = def.get("esc", [1.0, 1.0])
		var zona := str(def.get("zona", "todo"))
		for i in n:
			var x := rng.randf_range(-half, half)
			var z := rng.randf_range(-half, half)
			var h := height_at(x, z)
			var ok := punto_valido(x, z) and Vector2(x, z).length() > 8.0
			if zona == "bajo" and h > 3.0:
				ok = false
			if zona == "alto" and h < 3.0:
				ok = false
			var s := rng.randf_range(float(esc[0]), float(esc[1]))
			var giro := rng.randf() * TAU
			var b := Basis(Vector3.UP, giro).scaled(Vector3(s, s, s))
			if forma == "roca":
				b = Basis(Vector3.UP, giro).scaled(Vector3(s * 1.2, s * 0.6, s))
			if not ok:
				x = 9999.0
				h = -500.0
			for k in partes.size():
				var off: float = float(partes[k]["y"]) * s
				mms[k].set_instance_transform(i, Transform3D(b, Vector3(x, h + off, z)))
		for mm in mms:
			var inst := MultiMeshInstance3D.new()
			inst.multimesh = mm
			add_child(inst)

## Cielo y ambiente: el eclipse roto, auroras, particulas flotantes y el crater del volcan.
func _decor(perfil: Dictionary) -> void:
	cielo = Node3D.new()
	add_child(cielo)
	var eq := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(70, 70)
	eq.mesh = q
	var sm := ShaderMaterial.new()
	sm.shader = EclipseShader
	sm.set_shader_parameter("corona", _tc("corona", "#ffd98a"))
	eq.material_override = sm
	eq.position = Vector3(-38.0, 38.0, -95.0)
	cielo.add_child(eq)
	var au: Array = tema.get("aurora", [])
	if au.size() == 2:
		for k in 3:
			var m := MeshInstance3D.new()
			var qq := QuadMesh.new()
			qq.size = Vector2(220, 55)
			m.mesh = qq
			var mt := ShaderMaterial.new()
			mt.shader = AuroraShader
			mt.set_shader_parameter("c1", Color(str(au[0])))
			mt.set_shader_parameter("c2", Color(str(au[1])))
			m.material_override = mt
			var ang := deg_to_rad(-140.0 + 60.0 * float(k) + 13.0 * float(k))
			m.position = Vector3(cos(ang) * 115.0, 42.0 + 6.0 * float(k), sin(ang) * 115.0)
			cielo.add_child(m)
			m.look_at(Vector3(0.0, m.global_position.y, 0.0))
	var amb: Dictionary = tema.get("ambiente", {})
	if not amb.is_empty() and player != null:
		var p := CPUParticles3D.new()
		p.amount = int(float(amb["cantidad"]) * clampf(float(perfil.get("particulas", 24)) / 48.0, 0.4, 2.0))
		p.lifetime = float(amb["vida"])
		p.preprocess = p.lifetime
		p.local_coords = false
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(26.0, 8.0, 26.0)
		var g: Array = amb["gravedad"]
		p.gravity = Vector3(float(g[0]), float(g[1]), float(g[2]))
		p.initial_velocity_min = 0.0
		p.initial_velocity_max = 0.3
		var sph := SphereMesh.new()
		sph.radius = float(amb["tam"])
		sph.height = sph.radius * 2.0
		var pm := StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.albedo_color = Color(str(amb["color"]))
		sph.material = pm
		p.mesh = sph
		p.position = Vector3(0.0, 6.0, 0.0)
		player.add_child(p)
	if estilo == "volcan":
		var cx := 58.0
		var cz := -48.0
		var cy := height_at(cx, cz) + 0.6
		var disco := MeshInstance3D.new()
		var cil := CylinderMesh.new()
		cil.top_radius = 7.0
		cil.bottom_radius = 7.0
		cil.height = 0.2
		var lm := StandardMaterial3D.new()
		lm.albedo_color = _tc("agua", "#ff6a2a")
		lm.emission_enabled = true
		lm.emission = _tc("agua", "#ff6a2a")
		lm.emission_energy_multiplier = 2.5
		cil.material = lm
		disco.mesh = cil
		disco.position = Vector3(cx, cy, cz)
		add_child(disco)
		var luz := OmniLight3D.new()
		luz.light_color = Color("ff7a3a")
		luz.light_energy = 3.0
		luz.omni_range = 40.0
		luz.position = Vector3(cx, cy + 3.0, cz)
		add_child(luz)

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
	var armas := _leer_json("res://data/armas.json")
	var ids: Array = guardado.data.get("equipo", [])
	if ids.is_empty():
		ids = ["portador", "orsolo_marek", "iskra_dorrel", "aldara_quinn"]
	var party: Array = []
	for id in ids:
		for p in pjs["personajes"]:
			if p["id"] == id:
				var q: Dictionary = p.duplicate(true)
				if id == "portador":
					q["nombre"] = guardado.nombre()
				var ar: Dictionary = armas.get("armas", {}).get(id, {})
				q["arma_ataque"] = float(ar.get("ataque_base", 0.0))
				q["arma_nombre"] = str(ar.get("nombre", ""))
				party.append(q)
	hud = CombatHud.new()
	add_child(hud)
	var nombres: Array = []
	var colores: Array = []
	for p in party:
		nombres.append(p["nombre"])
		colores.append(Color(str(cfg["elementos"][p["elemento"]]["color"])))
	hud.crear_equipo(nombres, colores)
	hud.set_jugador(player)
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
	combate.gemas_cambiadas.connect(hud.set_gemas)
	audio = AudioManager.new()
	add_child(audio)
	combate.audio = audio
	combate.setup(player, party, cfg, self, camera_rig, perfil, prog, guardado)
	audio.musica.call_deferred()
	var spawner := EnemySpawner.new()
	add_child(spawner)
	spawner.setup(self, player, combate, cfg, ens["enemigos"], prog, guardado, nacion)
	_misiones(prog, pjs, spawner)

func _misiones(prog: Dictionary, pjs: Dictionary, spawner) -> void:
	_pjs_lista = pjs.get("personajes", [])
	quests = QuestManager.new()
	quests.setup(guardado, _leer_json("res://data/misiones.json"))
	var refrescar_mision := func() -> void:
		var m: Dictionary = quests.actual()
		if m.is_empty():
			hud.set_mision("", "")
		else:
			hud.set_mision(str(m["titulo"]), quests.texto_objetivo(m))
	quests.mision_cambiada.connect(refrescar_mision)
	quests.recompensa.connect(func(_g, _m, _l) -> void:
		combate.botin.emit(int(guardado.data.get("monedas", 0)), int(guardado.data.get("libros", 0)))
		combate.gemas_cambiadas.emit(int(guardado.data.get("eclypsegemas", 0))))
	spawner.enemigo_derrotado.connect(quests.derrotado)
	combate.progreso_cambiado.connect(func(_a, _b, _c, _d, _e, _f, _g) -> void: quests.nivel(combate.nivel_promedio()))
	quests.viaje(nacion)
	quests.nivel(combate.nivel_promedio())
	refrescar_mision.call()
	hud.menu.connect(func() -> void: _abrir_menu(prog))

func _abrir_menu(prog: Dictionary) -> void:
	if _menu != null and is_instance_valid(_menu):
		return
	_menu = MenuScreen.new()
	add_child(_menu)
	_menu.configurar(guardado, quests, _leer_json("res://data/banners.json"), _leer_json("res://data/eventos.json"), _pjs_lista, bool(prog.get("modo_prueba", false)))
	_menu.recursos_cambiados.connect(func() -> void:
		combate.botin.emit(int(guardado.data.get("monedas", 0)), int(guardado.data.get("libros", 0)))
		combate.gemas_cambiadas.emit(int(guardado.data.get("eclypsegemas", 0)))
		guardado.guardar())
