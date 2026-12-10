extends Node
## Cena da partida: mesa 3D, personagens, HUD touch, eventos animados.

signal acted
var S: Dictionary
var logic := MatchLogic.new()
var models: Array = []
var world: Node3D
var cam: Camera3D
var cam_target := Vector3(0, 1.2, 0)
var shake_amt := 0.0
var ui: Control
var hp_rows: Array = [[], []]
var lbl_status: Label
var lbl_cup: Label
var lbl_mod: Label
var lbl_banner: Label
var speech_box: PanelContainer
var speech_name: Label
var speech_txt: Label
var speech_id := 0
var flash: ColorRect
var action_bar: VBoxContainer
var items_row: HBoxContainer
var btn_bite: Button
var btn_offer: Button
var btn_pass: Button
var hint_box: PanelContainer
var hint_lbl: Label
var pending: Dictionary = {}
var selected_item := -1
var mem := {"player_aggr": 0.5}
var cup_node: Node3D
var cup_seeds: Array = []
var seed_node: MeshInstance3D
var pcid := "ameixa"
var ocid := "gil"
var diff := 1
var hint_n := 0
var done := false
var mirror_survived := false
var pause_layer: CanvasLayer
var autoplay := false

func _ready() -> void:
	S = Game.session
	pcid = S.get("player", "ameixa")
	ocid = S.get("opp", "gil")
	diff = int(S.get("diff", 1))
	autoplay = bool(S.get("autoplay", false))
	var abil := [CharacterDB.CHARS[pcid].ability, CharacterDB.CHARS[ocid].ability]
	logic.setup(S.get("cfg", {}), abil, S.get("hp_carry", []))
	_build_world()
	_build_hud()
	Sfx.music("music_match")
	await _intro()
	await _run()

# ---------------- mundo 3D ----------------
func _build_world() -> void:
	world = Node3D.new()
	add_child(world)
	Tavern.build(world)
	for i in 2:
		var m := FruitModel.new()
		world.add_child(m)
		m.build(pcid if i == 0 else ocid)
		m.position = Vector3(-1.75 if i == 0 else 1.75, 0, 0)
		m.rotation.y = PI / 3.2 if i == 0 else -PI / 3.2
		models.append(m)
	models[1].look_at_dir(Vector2(-0.6, 0))
	models[0].look_at_dir(Vector2(0.6, 0))
	# calice
	cup_node = Node3D.new()
	cup_node.position = Vector3(0, 0.85, 0)
	world.add_child(cup_node)
	var cup := CylinderMesh.new()
	cup.top_radius = 0.24
	cup.bottom_radius = 0.15
	cup.height = 0.34
	cup.radial_segments = 20
	var cm := MeshInstance3D.new()
	cm.mesh = cup
	cm.material_override = Mats.plain(Color("b88a3a"), 0.3, 0.9)
	cm.position.y = 0.17
	cup_node.add_child(cm)
	var inner := CylinderMesh.new()
	inner.top_radius = 0.2
	inner.bottom_radius = 0.2
	inner.height = 0.01
	var im := MeshInstance3D.new()
	im.mesh = inner
	im.material_override = Mats.plain(Color("0a0604"), 1.0)
	im.position.y = 0.345
	cup_node.add_child(im)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.225
	rim.outer_radius = 0.25
	var rm := MeshInstance3D.new()
	rm.mesh = rim
	rm.material_override = Mats.plain(Color("d8a850"), 0.25, 1.0)
	rm.position.y = 0.34
	cup_node.add_child(rm)
	var sd := SphereMesh.new()
	sd.radius = 0.05
	sd.height = 0.1
	sd.radial_segments = 8
	sd.rings = 4
	for i in 8:
		var s := MeshInstance3D.new()
		s.mesh = sd
		s.material_override = Mats.plain(Color("5a4020"), 0.6)
		var a := float(i) / 8.0 * TAU
		s.position = Vector3(cos(a) * 0.1, 0.33, sin(a) * 0.1)
		s.scale = Vector3(1, 0.7, 0.8)
		cup_node.add_child(s)
		cup_seeds.append(s)
	seed_node = MeshInstance3D.new()
	seed_node.mesh = sd
	seed_node.scale = Vector3(1.4, 1.4, 1.4)
	seed_node.visible = false
	world.add_child(seed_node)
	cam = Camera3D.new()
	cam.fov = 38
	cam.position = Vector3(0, 1.8, 4.3)
	world.add_child(cam)
	cam.current = true
	_refresh_cup()

func shot(name: String, dur: float = 0.6) -> void:
	var p := Vector3(0, 1.8, 4.3)
	var t := Vector3(0, 1.2, 0)
	var f := 38.0
	match name:
		"opp":
			p = Vector3(0.9, 1.9, 3.4)
			t = Vector3(1.75, 1.55, 0)
			f = 38.0
		"player":
			p = Vector3(-0.9, 1.9, 3.4)
			t = Vector3(-1.75, 1.55, 0)
			f = 38.0
		"cup":
			p = Vector3(0, 1.55, 1.8)
			t = Vector3(0, 0.95, 0)
			f = 40.0
		"pov":
			p = Vector3(-3.1, 2.0, 1.6)
			t = Vector3(1.4, 1.25, -0.3)
			f = 45.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "position", p, dur)
	tw.tween_property(self, "cam_target", t, dur)
	tw.tween_property(cam, "fov", f, dur)

func _process(delta: float) -> void:
	if cam == null:
		return
	var off := Vector3.ZERO
	if shake_amt > 0.001:
		off = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake_amt
		shake_amt = lerpf(shake_amt, 0.0, delta * 6.0)
	cam.look_at(cam_target)
	cam.h_offset = off.x
	cam.v_offset = off.y

func _refresh_cup() -> void:
	var n: int = logic.cup.size()
	for i in cup_seeds.size():
		cup_seeds[i].visible = i < mini(n, 8)

# ---------------- HUD ----------------
func _style(c: Color, r: int = 20) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(r)
	sb.border_color = Color(0, 0, 0, 0.7)
	sb.set_border_width_all(3)
	return sb

func _hp_panel(side: int, cid: String) -> Control:
	var pc := PanelContainer.new()
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	var nl := Ui.lbl(CharacterDB.CHARS[cid].name + (" (você)" if side == 0 else ""), 26, Ui.AMBER)
	nl.autowrap_mode = TextServer.AUTOWRAP_OFF
	vb.add_child(nl)
	var row := HBoxContainer.new()
	vb.add_child(row)
	for i in logic.max_hp:
		var p := Panel.new()
		p.custom_minimum_size = Vector2(34, 34)
		p.add_theme_stylebox_override("panel", _style(Ui.SAP, 17))
		row.add_child(p)
		hp_rows[side].append(p)
	return pc

func _build_hud() -> void:
	ui = Ui.root_control(self)
	var root := MarginContainer.new()
	ui.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 14)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(col)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	# esquerda: jogador + pausa
	var lcol := VBoxContainer.new()
	lcol.custom_minimum_size = Vector2(330, 0)
	lcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(lcol)
	lcol.add_child(_hp_panel(0, pcid))
	var pb := Ui.btn("II", _pause, Vector2(84, 84))
	lcol.add_child(pb)
	# centro
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(mid)
	lbl_status = Ui.lbl("", 34, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_cup = Ui.lbl("", 26, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_mod = Ui.lbl("", 22, Color("c0a0e0"), HORIZONTAL_ALIGNMENT_CENTER)
	for l in [lbl_status, lbl_cup, lbl_mod]:
		l.add_theme_constant_override("outline_size", 8)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		mid.add_child(l)
	speech_box = PanelContainer.new()
	speech_box.modulate.a = 0.0
	speech_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_child(speech_box)
	var sv := VBoxContainer.new()
	speech_box.add_child(sv)
	speech_name = Ui.lbl("", 24, Ui.AMBER)
	speech_txt = Ui.lbl("", 30)
	sv.add_child(speech_name)
	sv.add_child(speech_txt)
	# direita: oponente
	var rcol := VBoxContainer.new()
	rcol.custom_minimum_size = Vector2(330, 0)
	rcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(rcol)
	rcol.add_child(_hp_panel(1, ocid))
	# espaco + dica + barra de acoes
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sp)
	var hrow := HBoxContainer.new()
	hrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(hrow)
	hint_box = PanelContainer.new()
	hint_box.custom_minimum_size = Vector2(520, 0)
	hint_lbl = Ui.lbl("", 24)
	hint_box.add_child(hint_lbl)
	hint_box.visible = false
	hrow.add_child(hint_box)
	action_bar = VBoxContainer.new()
	action_bar.add_theme_constant_override("separation", 8)
	action_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(action_bar)
	items_row = HBoxContainer.new()
	items_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_bar.add_child(items_row)
	var main_row := HBoxContainer.new()
	main_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_bar.add_child(main_row)
	btn_bite = Ui.btn("MORDER", func(): _choose({"t": "bite"}), Vector2(330, 110))
	btn_offer = Ui.btn("OFERECER", func(): _choose({"t": "offer"}), Vector2(330, 110))
	btn_pass = Ui.btn("PASSAR", func(): _choose({"t": "pass"}), Vector2(250, 110))
	for b in [btn_bite, btn_offer, btn_pass]:
		main_row.add_child(b)
	# banner central
	var cc := CenterContainer.new()
	ui.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_banner = Ui.lbl("", 42, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_banner.custom_minimum_size = Vector2(1000, 0)
	lbl_banner.add_theme_constant_override("outline_size", 12)
	lbl_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_banner.modulate.a = 0.0
	lbl_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(lbl_banner)
	flash = ColorRect.new()
	flash.color = Color(0.8, 0.05, 0.02, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(flash)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_set_actions(false)
	_refresh_hud()

func _set_actions(on: bool) -> void:
	action_bar.visible = on
	if on:
		_refresh_items()

func _refresh_items() -> void:
	for c in items_row.get_children():
		c.queue_free()
	selected_item = -1
	if logic.items_allowed():
		for i in logic.items[0].size():
			var id: String = logic.items[0][i]
			var b := Ui.btn(MatchLogic.ITEMS[id].name, Callable(), Vector2(210, 74))
			b.add_theme_font_size_override("font_size", 22)
			var idx: int = i
			b.pressed.connect(func(): _tap_item(idx, b))
			items_row.add_child(b)
	if logic.ability_ready(0):
		var ab: Dictionary = CharacterDB.ABILITIES[logic.abil[0]]
		var b2 := Ui.btn("★ " + ab.name, Callable(), Vector2(260, 74))
		b2.add_theme_font_size_override("font_size", 22)
		b2.pressed.connect(func(): _tap_ability(b2))
		items_row.add_child(b2)
	btn_pass.visible = logic.can_pass(0)

func _tap_item(idx: int, b: Button) -> void:
	Sfx.play("click")
	var id: String = logic.items[0][idx]
	if selected_item == idx:
		_choose({"t": "item", "idx": idx})
		return
	selected_item = idx
	hint(MatchLogic.ITEMS[id].name + ": " + MatchLogic.ITEMS[id].desc + "\n(toque de novo para usar)")

func _tap_ability(b: Button) -> void:
	Sfx.play("click")
	var ab: Dictionary = CharacterDB.ABILITIES[logic.abil[0]]
	if selected_item == 99:
		_choose({"t": "ability"})
		return
	selected_item = 99
	hint(ab.name + ": " + ab.desc + "\n(toque de novo para usar)")

func hint(text: String) -> void:
	hint_lbl.text = text
	hint_box.visible = true

func _refresh_hud() -> void:
	for side in 2:
		for i in hp_rows[side].size():
			var on: bool = i < int(logic.hp[side])
			hp_rows[side][i].add_theme_stylebox_override("panel", _style(Ui.SAP if on else Color(0.15, 0.1, 0.08), 17))
	var c := logic.counts()
	lbl_cup.text = "Cálice: %d sementes  (%d podres · %d sãs)" % [logic.cup.size(), c[1], c[0]]
	if logic.modifier == "nenhum" or logic.modifier_hidden:
		lbl_mod.text = "Carga %d" % logic.reload_no if logic.modifier == "nenhum" or logic.modifier_hidden else ""
		if logic.modifier_hidden:
			lbl_mod.text = "Carga %d  ·  ??" % logic.reload_no
	else:
		lbl_mod.text = "Carga %d  ·  %s" % [logic.reload_no, MatchLogic.MODIFIERS[logic.modifier].split(":")[0]]
	_refresh_cup()

func banner(text: String, dur: float = 1.6, color: Color = Color.WHITE) -> void:
	lbl_banner.text = text
	lbl_banner.add_theme_color_override("font_color", color)
	var tw := create_tween()
	tw.tween_property(lbl_banner, "modulate:a", 1.0, 0.15)
	tw.tween_interval(dur)
	tw.tween_property(lbl_banner, "modulate:a", 0.0, 0.3)

func say(who: int, text: String) -> void:
	if text == "":
		return
	speech_id += 1
	var my := speech_id
	var cid: String = pcid if who == 0 else ocid
	speech_name.text = CharacterDB.CHARS[cid].name
	speech_txt.text = text
	speech_txt.visible_ratio = 0.0
	var tw := create_tween()
	tw.tween_property(speech_box, "modulate:a", 1.0, 0.15)
	tw.tween_property(speech_txt, "visible_ratio", 1.0, 0.03 * text.length())
	models[who].speak(0.03 * text.length() + 0.2)
	await Game.wait(0.03 * text.length() + 1.6)
	if my == speech_id:
		create_tween().tween_property(speech_box, "modulate:a", 0.0, 0.3)

func _choose(a: Dictionary) -> void:
	pending = a
	acted.emit()

# ---------------- fluxo ----------------
func _intro() -> void:
	shot("wide", 0.01)
	await Game.wait(0.6)
	shot("opp", 1.2)
	await Game.wait(0.8)
	say(1, CharacterDB.line(ocid, "intro"))
	await Game.wait(1.8)
	shot("wide", 0.9)
	await Game.wait(0.5)
	await _play_events()

func _run() -> void:
	while logic.winner == -1 and not done:
		if logic.turn == 0:
			await _player_turn()
		else:
			await _ai_turn()
	if not done:
		await _end_match()

func _player_turn() -> void:
	lbl_status.text = "SUA VEZ"
	models[0].set_expr("neutral")
	if bool(S.get("hints", false)) and hint_n < 4:
		var hs := [
			"MORDER: você come a próxima semente. Se for sã, joga de novo. Se for podre, perde Seiva e passa a vez.",
			"OFERECER: o oponente come a próxima semente. Sempre passa a vez.",
			"Os números do cálice mostram quantas sementes sãs e podres restam. Calcule o risco!",
			"Itens e a habilidade ★ não gastam o turno. Toque duas vezes para usar.",
		]
		hint(hs[hint_n])
		hint_n += 1
	else:
		hint_box.visible = false
	_set_actions(true)
	var a: Dictionary
	if autoplay:
		await Game.wait(0.3)
		a = FruitAI.decide(logic, 0, CharacterDB.CHARS[pcid].ai, 1, {"player_aggr": 0.5})
	else:
		await acted
		a = pending
	_set_actions(false)
	if not logic.do(0, a):
		return
	_update_mem()
	await _play_events()

func _ai_turn() -> void:
	lbl_status.text = "VEZ DE " + CharacterDB.CHARS[ocid].name.to_upper()
	await Game.wait(0.5)
	shot("opp", 0.7)
	var a := FruitAI.decide(logic, 1, CharacterDB.CHARS[ocid].ai, diff, mem)
	models[1].set_expr(a.get("emote", "neutral"))
	await Game.wait(randf_range(0.9, 1.7))
	if not logic.do(1, a):
		a = {"t": "bite"}
		logic.do(1, a)
	await _play_events()
	if logic.winner == -1:
		models[1].set_expr("neutral")
		shot("wide", 0.7)

func _update_mem() -> void:
	var o: int = logic.st.offers[0]
	var b: int = logic.st.bites[0]
	var p: int = logic.st.passes[0]
	if o + b + p > 0:
		mem.player_aggr = float(o) / float(o + b + p)

func _play_events() -> void:
	for e in logic.take_events():
		await _play_event(e)
		_refresh_hud()

func _play_event(e: Dictionary) -> void:
	match e.k:
		"reload":
			Sfx.play("shake")
			_cup_shake()
			shot("cup", 0.5)
			banner("CARGA %d — %d sementes: %d podres, %d sãs" % [e.reload_no, e.n, e.rotten, e.healthy], 1.8, Ui.AMBER)
			await Game.wait(1.2)
			if e.modifier != "nenhum":
				if e.modifier == "?":
					banner("Algo mudou nas regras...", 1.6, Color("c0a0e0"))
				else:
					banner(MatchLogic.MODIFIERS[e.modifier], 2.4, Color("c0a0e0"))
				await Game.wait(1.6)
			shot("wide", 0.6)
		"turn":
			pass
		"item":
			Sfx.play("item")
			var n: String = MatchLogic.ITEMS[e.id].name
			banner("%s usa %s" % ["Você" if e.p == 0 else CharacterDB.CHARS[ocid].name, n], 1.2)
			models[e.p].set_pose("point", 0.25)
			say(e.p, CharacterDB.line(pcid if e.p == 0 else ocid, "item"))
			await Game.wait(0.9)
			models[e.p].set_pose("rest", 0.3)
		"peek":
			if e.p == 0:
				Sfx.play("tick")
				banner("Próxima semente: " + ("PODRE" if e.seed == 1 else "SÃ"), 1.8, Ui.ROT if e.seed == 1 else Ui.SAP)
				await Game.wait(1.2)
			else:
				models[1].set_expr("smug")
				await Game.wait(0.5)
		"discard":
			Sfx.play("whoosh")
			banner("Semente descartada: " + ("PODRE" if e.seed == 1 else "SÃ"), 1.4, Ui.ROT if e.seed == 1 else Ui.SAP)
			await Game.wait(1.0)
		"heal":
			Sfx.play("heal")
			banner("%s recupera Seiva" % ("Você" if e.p == 0 else CharacterDB.CHARS[ocid].name), 1.0, Ui.SAP)
			models[e.p].set_expr("happy")
			await Game.wait(0.8)
			models[e.p].set_expr("neutral")
		"shield_block":
			Sfx.play("shield")
			banner("O Véu bloqueou a semente!", 1.2, Color("c0a0e0"))
			await Game.wait(0.8)
		"shuffle":
			Sfx.play("shake")
			_cup_shake()
			banner("O cálice foi alterado!", 1.2, Ui.AMBER)
			await Game.wait(0.9)
		"ability":
			Sfx.play("item")
			banner(CharacterDB.ABILITIES[e.id].name + "!", 1.2, Ui.AMBER)
			models[e.p].set_pose("point", 0.25)
			await Game.wait(0.8)
			models[e.p].set_pose("rest", 0.3)
		"pass":
			models[e.p].set_pose("shrug", 0.3)
			banner("%s passa a vez" % ("Você" if e.p == 0 else CharacterDB.CHARS[ocid].name), 1.0)
			say(e.p, CharacterDB.line(pcid if e.p == 0 else ocid, "pass"))
			await Game.wait(1.0)
			models[e.p].set_pose("rest", 0.3)
		"skipped":
			Sfx.play("creak")
			banner("Cipó Atado! %s perde o turno" % ("Você" if e.p == 0 else CharacterDB.CHARS[ocid].name), 1.6, Ui.AMBER)
			await Game.wait(1.2)
		"extra_turn":
			banner("Semente sã! Joga de novo.", 1.0, Ui.SAP)
			await Game.wait(0.5)
		"modifier_reveal":
			banner("Revelado: " + MatchLogic.MODIFIERS[e.modifier], 2.0, Color("c0a0e0"))
			await Game.wait(1.4)
		"eat":
			await _anim_eat(e)
		"win":
			pass

func _cup_shake() -> void:
	var tw := create_tween()
	for i in 6:
		tw.tween_property(cup_node, "rotation:z", (0.12 if i % 2 == 0 else -0.12), 0.05)
	tw.tween_property(cup_node, "rotation:z", 0.0, 0.05)

func _mouth_pos(who: int) -> Vector3:
	var d: Dictionary = CharacterDB.CHARS[pcid if who == 0 else ocid]
	return models[who].head.to_global(Vector3(d.face.x, d.face.y - 0.2, d.face.z + 0.06))

func _anim_eat(e: Dictionary) -> void:
	var src: int = e.src
	var tgt: int = e.target
	var rotten: bool = e.seed == 1
	shot("cup", 0.4)
	_cup_shake()
	Sfx.play("shake")
	models[src].set_pose("reach", 0.3)
	await Game.wait(0.55)
	if e.mirrored:
		banner("O Espelho Podre devolveu a semente!", 1.4, Color("c0a0e0"))
	seed_node.material_override = Mats.plain(Color("5a4020"), 0.6)
	seed_node.global_position = cup_node.global_position + Vector3(0, 0.4, 0)
	seed_node.visible = true
	Sfx.play("whoosh")
	shot("opp" if tgt == 1 else "player", 0.6)
	var mouth := _mouth_pos(tgt)
	var tw := create_tween()
	tw.tween_property(seed_node, "global_position", Vector3(lerpf(0, mouth.x, 0.5), 1.7, mouth.z + 0.2), 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_property(seed_node, "global_position", mouth, 0.3).set_trans(Tween.TRANS_SINE)
	if tgt != src:
		models[src].set_pose("point", 0.3)
		models[tgt].set_expr("scared")
	else:
		models[tgt].set_pose("mouth", 0.4)
		models[tgt].set_expr("shocked")
	await tw.finished
	Sfx.play("bite")
	seed_node.visible = false
	await Game.wait(0.25)
	if rotten:
		seed_node.visible = false
		Sfx.play("rot")
		_burst(mouth, Color("6a8a1a"), 36)
		if int(e.dmg) > 0:
			models[tgt].set_expr("hurt")
			models[tgt].flinch()
			Sfx.play("hurt")
			if tgt == 0:
				if Save.data.settings.shake:
					shake_amt = 0.12
				flash.color.a = 0.55
				create_tween().tween_property(flash, "color:a", 0.0, 0.6)
				if logic.hp[0] <= 1:
					Sfx.play("heartbeat")
			else:
				shake_amt = 0.04
			banner("PODRE!  -%d Seiva" % e.dmg, 1.4, Ui.ROT)
			say(tgt, CharacterDB.line(pcid if tgt == 0 else ocid, "hurt"))
			if e.mirrored and tgt == 0 and logic.hp[0] > 0:
				mirror_survived = true
		else:
			models[tgt].set_expr("smug")
			banner("PODRE... mas o escudo segurou!", 1.4, Color("c0a0e0"))
		# reacao do outro
		var other := 1 - tgt
		if other == 1:
			models[1].set_expr("smug")
		else:
			models[0].set_expr("neutral")
	else:
		Sfx.play("swallow")
		Sfx.play("good", -4.0)
		_burst(mouth, Color("e8c040"), 18)
		models[tgt].set_expr("happy")
		banner("SÃ!", 1.0, Ui.SAP)
		if tgt == 1 and randf() < 0.5:
			say(1, CharacterDB.line(ocid, "smug"))
	await Game.wait(1.1)
	for m in models:
		m.set_pose("rest", 0.4)
		m.set_expr("neutral")
	_refresh_hud()

func _burst(pos: Vector3, col: Color, n: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = n
	p.lifetime = 0.9
	p.explosiveness = 1.0
	p.direction = Vector3(0, 1, 0)
	p.spread = 80.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.8
	p.gravity = Vector3(0, -3.0, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.025
	sm.height = 0.05
	sm.radial_segments = 6
	sm.rings = 3
	p.mesh = sm
	p.material_override = Mats.glow(col, 2.0)
	world.add_child(p)
	p.global_position = pos
	get_tree().create_timer(1.5).timeout.connect(p.queue_free)

# ---------------- fim ----------------
func _end_match() -> void:
	_set_actions(false)
	hint_box.visible = false
	var won: bool = logic.winner == 0
	lbl_status.text = ""
	var w := 0 if won else 1
	var l := 1 - w
	models[l].set_expr("hurt")
	models[w].set_expr("smug" if not won else "happy")
	shot("player" if won else "opp", 1.0)
	Sfx.play("win" if won else "lose")
	await Game.wait(0.8)
	say(w, CharacterDB.line(pcid if w == 0 else ocid, "win"))
	await Game.wait(1.2)
	say(l, CharacterDB.line(pcid if l == 0 else ocid, "lose"))
	await Game.wait(2.2)
	var res := {"won": won, "mode": S.get("mode", "partida"), "player": pcid, "opp": ocid, "diff": diff, "hp_left": int(logic.hp[0]), "turns": logic.turn_no, "st": logic.st, "mirror_survived": mirror_survived}
	if not bool(S.get("practice", false)):
		Save.record_match(res)
	_show_result(res)

func _show_result(res: Dictionary) -> void:
	var layer := Ui.root_control(self)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var vb := Ui.panel(layer, Control.PRESET_CENTER, Vector2(760, 420))
	var won: bool = res.won
	vb.add_child(Ui.lbl("VITÓRIA" if won else "DERROTA", 64, Ui.SAP if won else Ui.ROT, HORIZONTAL_ALIGNMENT_CENTER))
	var st: Dictionary = res.st
	vb.add_child(Ui.lbl("Turnos: %d   Seiva restante: %d\nPodres comidas: %d   Itens usados: %d   Dano causado: %d" % [res.turns, res.hp_left, st.rotten_eaten[0], st.items_used[0], st.damage_dealt[0]], 28, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(row)
	var mode: String = S.get("mode", "partida")
	var finish := func():
		_return_to_flow(res)
	if mode == "historia" or mode == "desafio":
		row.add_child(Ui.btn("Continuar", finish))
		if not won:
			row.add_child(Ui.btn("Tentar de novo", func(): Game.go("match", S)))
	else:
		row.add_child(Ui.btn("Revanche", func(): Game.go("match", S)))
		row.add_child(Ui.btn("Menu", func(): Game.go("menu")))

func _return_to_flow(res: Dictionary) -> void:
	var mode: String = S.get("mode", "partida")
	if mode == "historia":
		Game.go("story", {"result": res, "chapter": S.get("chapter", 0)})
	elif mode == "desafio":
		var chain: Array = S.get("chain", [])
		if res.won and not chain.is_empty():
			var nxt: Dictionary = S.duplicate(true)
			nxt.opp = chain[0]
			nxt.chain = chain.slice(1)
			nxt.hp_carry = [res.hp_left, 99]
			Game.go("match", nxt)
		else:
			if res.won:
				Save.complete_challenge(S.challenge, 1 + (1 if int(res.hp_left) >= 3 else 0) + (1 if int(res.hp_left) >= int(logic.max_hp) else 0))
			Game.go("menu", {"page": "desafios"})
	else:
		Game.go("menu")

# ---------------- pausa ----------------
func _pause() -> void:
	if get_tree().paused:
		return
	get_tree().paused = true
	pause_layer = CanvasLayer.new()
	pause_layer.layer = 50
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_layer)
	var c := Control.new()
	c.theme = Ui.make_theme()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_layer.add_child(c)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(dim)
	var vb := Ui.panel(c, Control.PRESET_CENTER, Vector2(560, 400))
	vb.add_child(Ui.lbl("PAUSA", 56, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(Ui.btn("Continuar", func():
		get_tree().paused = false
		pause_layer.queue_free(), Vector2(480, 96)))
	vb.add_child(Ui.btn("Desistir da partida", func():
		get_tree().paused = false
		done = true
		var m: String = S.get("mode", "partida")
		if m == "historia":
			Game.go("story", {"chapter": S.get("chapter", 0), "quit": true})
		elif m == "desafio":
			Game.go("menu", {"page": "desafios"})
		else:
			Game.go("menu"), Vector2(480, 96)))
