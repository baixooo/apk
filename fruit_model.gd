class_name FruitModel
extends Node3D
## Personagem 3D procedural: silhueta por especie, rosto expressivo, bracos articulados, idle e piscadas.

const EXPR = {
	"neutral": {"brow": 0.0, "lid": 0.5, "tilt": 0.0, "open": 0.0, "pupil": 1.0},
	"smug": {"brow": -0.15, "lid": 0.62, "tilt": 0.45, "open": 0.0, "pupil": 1.0},
	"happy": {"brow": 0.1, "lid": 0.15, "tilt": 0.6, "open": 0.25, "pupil": 1.0},
	"scared": {"brow": 0.5, "lid": 0.0, "tilt": -0.35, "open": 0.5, "pupil": 0.55},
	"angry": {"brow": -0.55, "lid": 0.6, "tilt": -0.55, "open": 0.1, "pupil": 0.9},
	"hurt": {"brow": 0.55, "lid": 0.85, "tilt": -0.7, "open": 0.45, "pupil": 0.8},
	"shocked": {"brow": 0.25, "lid": 0.0, "tilt": 0.0, "open": 0.9, "pupil": 0.45},
	"sleepy": {"brow": 0.1, "lid": 0.9, "tilt": -0.1, "open": 0.0, "pupil": 1.0},
}
const POSES = {
	"rest": [-1.05, -0.25, 0.1],
	"reach": [-1.45, -0.1, 0.0],
	"mouth": [-0.75, -2.1, 0.15],
	"point": [-1.5, 0.0, -0.15],
	"hold": [-0.45, -2.3, 0.2],
	"shrug": [-0.35, -1.0, 0.45],
	"slam": [-1.7, 0.1, 0.0],
}

var cid := ""
var head: Node3D
var body: Node3D
var arms: Array = []   # [{sh, el}]
var eyes: Array = []   # [{lid, pupil}]
var brows: Array = []
var mouth_l: MeshInstance3D
var mouth_r: MeshInstance3D
var mouth_o: MeshInstance3D
var cur: Dictionary = {}
var tgt: Dictionary = {}
var t := randf() * 10.0
var blink := 2.0
var blink_amt := 0.0
var look := Vector2.ZERO
var look_tgt := Vector2.ZERO
var speak_t := 0.0
var fp_hide_head := false

func _mi(mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = pos
	m.visibility_range_end = 40.0
	(parent if parent else self).add_child(m)
	return m

func _sph(r: float, sc: Vector3, mat: Material, pos: Vector3, parent: Node3D, seg: int = 24) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = seg / 2
	var m := _mi(s, mat, pos, parent)
	m.scale = sc
	return m

func _cap(r: float, h: float, mat: Material, pos: Vector3, parent: Node3D) -> MeshInstance3D:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 16
	c.rings = 6
	return _mi(c, mat, pos, parent)

func _cone(rb: float, h: float, mat: Material, pos: Vector3, parent: Node3D, rt: float = 0.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = 12
	return _mi(c, mat, pos, parent)

func build(id: String) -> void:
	cid = id
	var d: Dictionary = CharacterDB.CHARS[id]
	var skin := Mats.fruit(d.color, 0.35 if d.species != "caroco" else 0.8, "rough" if d.species in ["caroco", "melao"] else ("cell" if d.species == "abacaxi" else ""))
	var shirt := Mats.plain(d.shirt, 0.9)
	var dark := Mats.plain(Color("1a1410"), 0.8)
	body = Node3D.new()
	add_child(body)
	# torso e gola
	_cap(0.3, 0.95, shirt, Vector3(0, 0.95, 0), body)
	_sph(0.34, Vector3(1, 0.5, 0.9), shirt, Vector3(0, 1.38, 0), body)
	if d.species == "caroco":
		_cone(0.5, 0.9, Mats.plain(Color("0e0e14"), 0.9), Vector3(0, 0.55, 0), body, 0.28)
	# pescoco de fruta (liga cabeca ao tronco)
	head = Node3D.new()
	head.position = Vector3(0, float(d.head_y) - 0.2, 0)
	body.add_child(head)
	_build_head(d.species, skin, dark, d)
	_build_face(d, skin)
	_build_arms(skin, shirt)
	set_expr("neutral", 0.0)
	set_pose("rest", 0.0)

func _build_head(sp: String, skin: Material, dark: Material, d: Dictionary) -> void:
	var leaf := Mats.fruit(Color("4f8a2a"), 0.5)
	match sp:
		"ameixa":
			_sph(0.46, Vector3(1, 1.05, 0.98), skin, Vector3.ZERO, head)
			_mi(_box(0.02, 0.3, 0.02), Mats.plain(Color("2f1738"), 0.9), Vector3(0, 0.15, 0.45), head)
			_cone(0.05, 0.22, Mats.plain(Color("5a4a2a"), 0.9), Vector3(0, 0.5, 0), head, 0.03)
			_sph(0.12, Vector3(1.6, 0.4, 0.8), leaf, Vector3(0.14, 0.55, 0), head).rotation.z = -0.5
		"melao":
			_sph(0.62, Vector3(1.1, 0.95, 1.0), skin, Vector3.ZERO, head, 28)
			_cone(0.06, 0.15, Mats.plain(Color("5b5a2a"), 0.9), Vector3(0, 0.6, 0), head, 0.04)
			_bowtie(Vector3(0, -0.72, 0.15))
		"pera":
			_sph(0.52, Vector3(1, 0.95, 1), skin, Vector3(0, -0.12, 0), head)
			_sph(0.34, Vector3(1, 1.15, 1), skin, Vector3(0, 0.42, 0), head)
			var hat := _cone(0.3, 0.5, Mats.plain(Color("151218"), 0.5), Vector3(0, 0.98, 0), head, 0.3)
			_cone(0.46, 0.04, Mats.plain(Color("151218"), 0.5), Vector3(0, 0.74, 0), head, 0.46)
			_cone(0.31, 0.08, Mats.plain(Color("8a1d1d"), 0.5), Vector3(0, 0.8, 0), head, 0.31)
			hat.name = "hat"
		"uva":
			_sph(0.4, Vector3(1, 1.05, 1), skin, Vector3.ZERO, head)
			for i in 11:
				var a := float(i) / 11.0 * TAU
				var y := sin(float(i) * 2.3) * 0.28
				_sph(0.2, Vector3.ONE, skin, Vector3(cos(a) * 0.36, y + 0.05, sin(a) * 0.32 - 0.1), head, 16)
			_sph(0.2, Vector3.ONE, skin, Vector3(0.0, 0.4, -0.05), head, 16)
			_cone(0.04, 0.3, Mats.plain(Color("4a5a22"), 0.9), Vector3(0, 0.68, -0.05), head, 0.03)
			_sph(0.14, Vector3(1.8, 0.35, 1), leaf, Vector3(0.2, 0.62, -0.05), head).rotation.z = -0.4
		"abacaxi":
			_sph(0.5, Vector3(1, 1.3, 1), skin, Vector3(0, 0.05, 0), head)
			var crown := Mats.fruit(Color("3f7a2a"), 0.5)
			for i in 10:
				var a := float(i) / 10.0 * TAU
				var c := _cone(0.07, 0.75, crown, Vector3(cos(a) * 0.14, 0.85, sin(a) * 0.14), head, 0.0)
				c.rotation = Vector3(sin(a) * 0.5, 0, -cos(a) * 0.5)
			var c2 := _cone(0.07, 0.85, crown, Vector3(0, 0.98, 0), head, 0.0)
			c2.name = "crown"
			_bowtie(Vector3(0, -0.72, 0.05), Color("a8201f"))
		"jabuticaba":
			_sph(0.38, Vector3(1, 1.0, 1), skin, Vector3.ZERO, head)
			var cloak := Mats.plain(Color("2a1a38"), 0.95)
			_sph(0.46, Vector3(1, 1.05, 0.8), cloak, Vector3(0, 0.02, -0.14), head)
			_cone(0.34, 0.65, cloak, Vector3(0, 0.46, -0.08), head, 0.02)
		"pimenta":
			var p := _cap(0.28, 1.15, skin, Vector3(0, 0.1, 0), head)
			p.rotation.z = 0.22
			_cone(0.07, 0.4, Mats.fruit(Color("2e6a22"), 0.5), Vector3(0.18, 0.78, 0), head, 0.1).rotation.z = 0.7
			_sph(0.12, Vector3(1, 1, 1), Mats.fruit(Color("2e6a22"), 0.5), Vector3(0.1, 0.7, 0), head)
		"caroco":
			_sph(0.6, Vector3(1.0, 1.25, 1.0), skin, Vector3(0, 0.1, 0), head, 28)
			_mi(_box(0.5, 0.025, 0.04), Mats.glow(Color("e8a020"), 2.0), Vector3(0, 0.55, 0.52), head).rotation.z = -0.2
			for i in 7:
				var a := float(i) / 7.0 * TAU
				var r := _cone(0.045, 1.0, Mats.plain(Color("2f1d10"), 0.9), Vector3(cos(a) * 0.35, -0.85, sin(a) * 0.3), head, 0.01)
				r.rotation = Vector3(sin(a) * 0.5, 0, -cos(a) * 0.5)

func _box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b

func _bowtie(pos: Vector3, col: Color = Color("2a2a30")) -> void:
	var m := Mats.plain(col, 0.7)
	_cone(0.12, 0.2, m, pos + Vector3(-0.1, 0, 0), head, 0.0).rotation.z = 1.57
	_cone(0.12, 0.2, m, pos + Vector3(0.1, 0, 0), head, 0.0).rotation.z = -1.57

func _build_face(d: Dictionary, skin: Material) -> void:
	var f := Node3D.new()
	f.position = d.face
	head.add_child(f)
	var sep: float = d.eye_sep
	var er := sep * 0.62
	var white := Mats.plain(Color("f3ecd8"), 0.3)
	var pup_mat: Material = Mats.glow(Color("ffb020"), 2.5) if d.species in ["caroco", "jabuticaba"] else Mats.plain(Color("0c0806"), 0.2)
	var lid_mat: Material = Mats.plain(d.color.darkened(0.15), 0.5) if d.species != "jabuticaba" else Mats.plain(Color("2a1a38"), 0.8)
	for s in [-1, 1]:
		var root := Node3D.new()
		root.position = Vector3(s * sep, 0.08, 0)
		f.add_child(root)
		_sph(er, Vector3.ONE, white, Vector3.ZERO, root, 20)
		var pupil := _sph(er * 0.5, Vector3.ONE, pup_mat, Vector3(0, 0, er * 0.78), root, 12)
		var lid := _sph(er * 1.08, Vector3.ONE, lid_mat, Vector3(0, er * 1.9, er * 0.02), root, 20)
		eyes.append({"lid": lid, "pupil": pupil, "er": er})
		var brow := _mi(_box(sep * 1.1, 0.035, 0.04), Mats.plain(d.color.darkened(0.4), 0.7), Vector3(s * sep, 0.08 + er * 1.9, er * 0.55), f)
		brows.append({"n": brow, "s": s, "y": 0.08 + er * 1.9})
	var mm := Mats.plain(Color("140a08"), 0.6)
	mouth_l = _cap(0.022, sep * 1.0, mm, Vector3(-sep * 0.45, -0.17, er * 0.5), f)
	mouth_r = _cap(0.022, sep * 1.0, mm, Vector3(sep * 0.45, -0.17, er * 0.5), f)
	mouth_l.rotation.z = PI / 2.0
	mouth_r.rotation.z = PI / 2.0
	mouth_o = _sph(sep * 0.45, Vector3(1.0, 1.0, 0.35), Mats.plain(Color("1a0505"), 0.6), Vector3(0, -0.2, er * 0.45), f, 14)
	mouth_o.scale = Vector3(0.01, 0.01, 0.01)

func _build_arms(skin: Material, shirt: Material) -> void:
	for s in [-1, 1]:
		var sh := Node3D.new()
		sh.position = Vector3(s * 0.36, 1.32, 0)
		body.add_child(sh)
		_cap(0.075, 0.55, shirt, Vector3(0, -0.25, 0), sh)
		var el := Node3D.new()
		el.position = Vector3(0, -0.5, 0)
		sh.add_child(el)
		_cap(0.065, 0.5, skin, Vector3(0, -0.22, 0), el)
		_sph(0.1, Vector3(1, 1.2, 0.7), skin, Vector3(0, -0.5, 0), el, 12)
		for i in 3:
			_cap(0.022, 0.14, skin, Vector3((i - 1) * 0.045, -0.62, 0.03), el)
		arms.append({"sh": sh, "el": el, "s": s})

func hide_head_for_pov() -> void:
	fp_hide_head = true
	head.visible = false

# --- animacao ---
func set_expr(name: String, dur: float = 0.25) -> void:
	tgt = EXPR[name].duplicate()
	if dur <= 0.0:
		cur = tgt.duplicate()
		_apply_face(0.0)

func set_pose(name: String, dur: float = 0.35) -> void:
	var p: Array = POSES[name]
	for a in arms:
		var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(a.sh, "rotation:x", p[0], dur)
		tw.tween_property(a.sh, "rotation:z", p[2] * -a.s * -1.0, dur)
		tw.tween_property(a.el, "rotation:x", p[1], dur)

func pose_one(side: int, name: String, dur: float = 0.35) -> void:
	var p: Array = POSES[name]
	for a in arms:
		if a.s == side:
			var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_property(a.sh, "rotation:x", p[0], dur)
			tw.tween_property(a.sh, "rotation:z", p[2] * a.s, dur)
			tw.tween_property(a.el, "rotation:x", p[1], dur)

func look_at_dir(v: Vector2) -> void:
	look_tgt = v

func speak(dur: float = 0.8) -> void:
	speak_t = dur
	Sfx.voice3d(cid, self, int(dur / 0.1))

func flinch() -> void:
	var tw := create_tween()
	tw.tween_property(body, "position:z", -0.15, 0.06)
	tw.tween_property(body, "position:z", 0.0, 0.3).set_trans(Tween.TRANS_ELASTIC)

func _apply_face(delta: float) -> void:
	if cur.is_empty():
		return
	var k := minf(1.0, delta * 12.0) if delta > 0.0 else 1.0
	for key in tgt:
		cur[key] = lerpf(cur.get(key, tgt[key]), tgt[key], k)
	var lid_v: float = maxf(float(cur.lid), blink_amt)
	for e in eyes:
		var er: float = e.er
		e.lid.position.y = lerpf(er * 1.9, er * 0.05, clampf(lid_v, 0.0, 1.0))
		e.pupil.scale = Vector3.ONE * float(cur.pupil)
		e.pupil.position = Vector3(look.x * er * 0.35, look.y * er * 0.3, er * 0.78)
	for b in brows:
		b.n.rotation.z = float(cur.brow) * b.s
		b.n.position.y = b.y + float(cur.brow) * 0.03
	mouth_l.rotation.z = PI / 2.0 - float(cur.tilt) * 0.55
	mouth_r.rotation.z = PI / 2.0 + float(cur.tilt) * 0.55
	var op: float = float(cur.open) + (sin(t * 22.0) * 0.5 + 0.5) * 0.35 * (1.0 if speak_t > 0.0 else 0.0)
	var show: bool = op > 0.05
	mouth_o.scale = Vector3(1.0, op * 1.2 + 0.05, 0.35) if show else Vector3(0.01, 0.01, 0.01)
	mouth_l.visible = not (op > 0.5)
	mouth_r.visible = not (op > 0.5)

func _process(delta: float) -> void:
	if body == null:
		return
	t += delta
	body.position.y = sin(t * 1.5) * 0.012
	body.rotation.z = sin(t * 0.7) * 0.015
	if not fp_hide_head:
		look = look.lerp(look_tgt, minf(1.0, delta * 6.0))
		head.rotation.y = look.x * 0.35 + sin(t * 0.6) * 0.04
		head.rotation.x = -look.y * 0.2 + sin(t * 0.9) * 0.015
	blink -= delta
	if blink <= 0.0:
		blink = randf_range(2.0, 5.0)
		blink_amt = 1.0
	blink_amt = maxf(0.0, blink_amt - delta * 9.0)
	speak_t = maxf(0.0, speak_t - delta)
	_apply_face(delta)
