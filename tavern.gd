class_name Tavern
extends RefCounted
## Monta a taverna "Cesto Rachado" em codigo. Usa MultiMesh (instancing), occluder e luz com sombra seletiva.

const SPOTS = [Vector3(-3.7, 1.15, -2.6), Vector3(0, 1.9, -4.3), Vector3(3.9, 1.1, -2.4), Vector3(4.7, 1.3, 1.2)]

static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = mat
	m.position = pos
	m.rotation = rot
	parent.add_child(m)
	return m

static func _label(parent: Node3D, text: String, pos: Vector3, size: int, color: Color, rot_y: float = 0.0, emit: bool = false) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.004
	l.modulate = color
	l.position = pos
	l.rotation.y = rot_y
	l.outline_size = 6
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.shaded = not emit
	parent.add_child(l)
	return l

static func _multi(parent: Node3D, mesh: Mesh, mat: Material, xforms: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	parent.add_child(mi)

static func build(parent: Node3D, opts: Dictionary = {}) -> Dictionary:
	var shadows: int = int(Save.data.settings.shadows)
	var out: Dictionary = {}
	var room := Node3D.new()
	room.name = "Room"
	parent.add_child(room)
	var wood_dark := Mats.wood(Color("3b2616"))
	var wood_mid := Mats.wood(Color("5a3a20"))
	var wall_mat := Mats.wood(Color("3f5a22"), Vector3(5, 1, 1))
	# estrutura
	_box(room, Vector3(14, 0.2, 14), Vector3(0, -0.1, 0), Mats.wood(Color("2e1d10"), Vector3(1, 6, 1)))
	_box(room, Vector3(14, 4.2, 0.3), Vector3(0, 2.0, -5.0), wall_mat)
	_box(room, Vector3(0.3, 4.2, 14), Vector3(-6.0, 2.0, 0), wall_mat)
	_box(room, Vector3(0.3, 4.2, 14), Vector3(6.0, 2.0, 0), wall_mat)
	_box(room, Vector3(14, 0.3, 14), Vector3(0, 4.1, 0), wood_dark)
	for x in [-4.0, 0.0, 4.0]:
		_box(room, Vector3(0.35, 0.35, 12), Vector3(x, 3.85, 0), wood_dark)
	for z in [-3.0, 0.0, 3.0]:
		_box(room, Vector3(12, 0.3, 0.3), Vector3(0, 3.7, z), wood_dark)
	# mesa
	var table := Node3D.new()
	table.name = "Table"
	room.add_child(table)
	_box(table, Vector3(2.5, 0.1, 1.5), Vector3(0, 0.8, 0), Mats.wood(Color("7a4a24")))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			_box(table, Vector3(0.12, 0.8, 0.12), Vector3(sx * 1.1, 0.4, sz * 0.62), wood_dark)
	# cadeiras
	for s in [-1, 1]:
		_box(room, Vector3(0.7, 0.08, 0.7), Vector3(s * 1.95, 0.5, 0), wood_mid)
		_box(room, Vector3(0.08, 1.2, 0.7), Vector3(s * 2.3, 1.1, 0), wood_mid)
		for sz in [-1, 1]:
			_box(room, Vector3(0.08, 0.5, 0.08), Vector3(s * 1.7, 0.25, sz * 0.3), wood_dark)
	# balcao ao fundo
	_box(room, Vector3(4.0, 1.1, 0.8), Vector3(-3.7, 0.55, -3.9), wood_mid)
	_box(room, Vector3(4.2, 0.1, 1.0), Vector3(-3.7, 1.1, -3.9), Mats.wood(Color("7a4a24")))
	for i in 3:
		_box(room, Vector3(3.6, 0.08, 0.35), Vector3(-3.7, 1.6 + i * 0.6, -4.7), wood_mid)
	# frascos e barris (instancing)
	var jar := CylinderMesh.new()
	jar.top_radius = 0.1
	jar.bottom_radius = 0.1
	jar.height = 0.3
	jar.radial_segments = 10
	var jx: Array = []
	for i in 3:
		for j in 8:
			jx.append(Transform3D(Basis(), Vector3(-5.2 + j * 0.45, 1.8 + i * 0.6, -4.65)))
	_multi(room, jar, Mats.plain(Color("a8c040"), 0.2, 0.0, 0.6), jx)
	var barrel := CylinderMesh.new()
	barrel.top_radius = 0.38
	barrel.bottom_radius = 0.42
	barrel.height = 0.9
	barrel.radial_segments = 14
	var bx: Array = []
	for p in [Vector3(-5.3, 0.45, -1.0), Vector3(-5.3, 0.45, 0.0), Vector3(5.2, 0.45, 3.0), Vector3(-5.2, 0.45, 3.2), Vector3(5.2, 0.45, -3.8)]:
		bx.append(Transform3D(Basis(), p))
	_multi(room, barrel, wood_mid, bx)
	var crate := BoxMesh.new()
	crate.size = Vector3(0.7, 0.7, 0.7)
	var cx: Array = []
	for p in [Vector3(2.0, 0.35, -4.2), Vector3(2.7, 0.35, -4.3), Vector3(2.35, 1.05, -4.25), Vector3(5.3, 0.35, 1.8)]:
		cx.append(Transform3D(Basis(Vector3.UP, randf() * 0.4), p))
	_multi(room, crate, wood_dark, cx)
	# frutas penduradas (instancing)
	var fr := SphereMesh.new()
	fr.radius = 0.16
	fr.height = 0.32
	fr.radial_segments = 10
	fr.rings = 5
	var fx: Array = []
	for i in 14:
		var px := randf_range(-5.0, 5.0)
		var pz := randf_range(-4.0, 3.0)
		if absf(px) < 2.0 and absf(pz) < 1.6:
			continue
		fx.append(Transform3D(Basis(), Vector3(px, randf_range(2.6, 3.2), pz)))
	_multi(room, fr, Mats.fruit(Color("a05a2a"), 0.5, "cell"), fx)
	# placas e letreiros
	var sign_board := _box(room, Vector3(1.6, 0.9, 0.06), Vector3(1.8, 2.3, -4.8), Mats.wood(Color("8a5a2a")))
	sign_board.name = "RulesSign"
	_label(room, "REGRAS DO CESTO", Vector3(1.8, 2.6, -4.76), 44, Color("2a1405"))
	_label(room, "1. MORDA OU OFEREÇA\n2. O CÁLICE NÃO MENTE\n3. QUEM ZERA, DESCE", Vector3(1.8, 2.25, -4.76), 30, Color("2a1405"))
	if not opts.get("no_title", false):
		_label(room, "CESTO RACHADO", Vector3(-3.0, 3.3, -4.8), 80, Color("b8e040"), 0.0, true)
	var horse := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.12
	tor.outer_radius = 0.2
	horse.mesh = tor
	horse.material_override = Mats.plain(Color("5a5a60"), 0.4, 0.8)
	horse.position = Vector3(-1.2, 2.6, -4.82)
	horse.rotation.x = PI / 2.0
	room.add_child(horse)
	# janela / cortina vermelha
	_box(room, Vector3(0.1, 1.8, 1.0), Vector3(-5.8, 2.2, 1.6), Mats.glow(Color("7fbf3a"), 0.9))
	_box(room, Vector3(0.12, 2.8, 0.5), Vector3(-5.78, 2.0, 0.7), Mats.plain(Color("5a0c0c"), 0.95))
	_box(room, Vector3(0.12, 2.8, 0.5), Vector3(-5.78, 2.0, 2.5), Mats.plain(Color("5a0c0c"), 0.95))
	# porta da Prensa (direita) com grade
	_box(room, Vector3(0.2, 2.4, 1.4), Vector3(5.85, 1.2, 1.2), Mats.plain(Color("1c1410"), 0.9))
	for i in 5:
		_box(room, Vector3(0.1, 2.0, 0.07), Vector3(5.7, 1.2, 0.7 + i * 0.25), Mats.plain(Color("4a4a50"), 0.5, 0.9))
	_label(room, "PRENSA", Vector3(5.68, 2.6, 1.2), 56, Color("b3341f"), -PI / 2.0, true)
	# luzes
	var lamp := Node3D.new()
	lamp.name = "Lamp"
	lamp.position = Vector3(0, 2.7, 0)
	room.add_child(lamp)
	var cord := CylinderMesh.new()
	cord.top_radius = 0.015
	cord.bottom_radius = 0.015
	cord.height = 1.2
	var cm := MeshInstance3D.new()
	cm.mesh = cord
	cm.position = Vector3(0, 0.6, 0)
	cm.material_override = Mats.plain(Color.BLACK, 1.0)
	lamp.add_child(cm)
	var shade := CylinderMesh.new()
	shade.top_radius = 0.06
	shade.bottom_radius = 0.38
	shade.height = 0.3
	var sm := MeshInstance3D.new()
	sm.mesh = shade
	sm.material_override = Mats.plain(Color("2f4a18"), 0.5, 0.3)
	sm.position = Vector3(0, 0.1, 0)
	lamp.add_child(sm)
	var bulb := MeshInstance3D.new()
	var bs := SphereMesh.new()
	bs.radius = 0.1
	bs.height = 0.2
	bulb.mesh = bs
	bulb.material_override = Mats.glow(Color("d8ffa0"), 4.0)
	bulb.position = Vector3(0, -0.12, 0)
	lamp.add_child(bulb)
	var spot := SpotLight3D.new()
	spot.position = Vector3(0, -0.1, 0)
	spot.rotation.x = -PI / 2.0
	spot.spot_angle = 62.0
	spot.spot_range = 9.0
	spot.light_color = Color("e8f5a0")
	spot.light_energy = 5.0
	spot.shadow_enabled = shadows >= 1
	spot.spot_attenuation = 0.8
	lamp.add_child(spot)
	out["lamp_spot"] = spot
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 1.8, 3.0)
	fill.light_color = Color("a8c860")
	fill.light_energy = 0.8
	fill.omni_range = 9.0
	room.add_child(fill)
	var warm := OmniLight3D.new()
	warm.position = Vector3(-3.7, 2.2, -3.4)
	warm.light_color = Color("ff9a40")
	warm.light_energy = 1.2
	warm.omni_range = 5.0
	room.add_child(warm)
	out["warm"] = warm
	# poeira
	var dust := CPUParticles3D.new()
	dust.amount = 40 if shadows >= 1 else 16
	dust.lifetime = 7.0
	dust.preprocess = 7.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(3.5, 1.5, 3.0)
	dust.position = Vector3(0, 1.8, 0)
	dust.gravity = Vector3(0, -0.02, 0)
	dust.initial_velocity_min = 0.02
	dust.initial_velocity_max = 0.08
	dust.direction = Vector3(0, 1, 0)
	dust.spread = 180.0
	var dm := SphereMesh.new()
	dm.radius = 0.012
	dm.height = 0.024
	dm.radial_segments = 6
	dm.rings = 3
	dust.mesh = dm
	dust.material_override = Mats.glow(Color("dfeab0"), 1.5)
	room.add_child(dust)
	# occluder (culling) para o balcao
	var occ := OccluderInstance3D.new()
	var bo := BoxOccluder3D.new()
	bo.size = Vector3(4.0, 1.1, 0.8)
	occ.occluder = bo
	occ.position = Vector3(-3.7, 0.55, -3.9)
	room.add_child(occ)
	# ambiente
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.015, 0.008)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.2, 0.28, 0.12)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.09, 0.13, 0.05)
	env.fog_density = 0.035
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.15
	var we := WorldEnvironment.new()
	we.environment = env
	we.name = "WorldEnv"
	parent.add_child(we)
	out["env"] = env
	out["table"] = table
	return out
