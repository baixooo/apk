extends Node
## Modo Historia: dialogos cinematograficos, exploracao com pistas, partidas e finais multiplos.

var world: Node3D
var cam: Camera3D
var cam_target := Vector3(0, 1.2, 0)
var ui: Control
var layer_root: Control
var models: Array = []
var chapter := 0
var phase := ""
var spot := 0
var markers: Array = []
var clue_panel: Control
var lbl_spot: Label
var lbl_count: Label
var explore_t := 0.0
var dialog_wait := false
signal advanced

const SPOT_NAMES = ["Balcão", "Mural de avisos", "Mesa de canto", "Porta da Prensa"]

func _ready() -> void:
	var S: Dictionary = Game.session
	chapter = int(Save.data.story.chapter)
	world = Node3D.new()
	add_child(world)
	Tavern.build(world)
	cam = Camera3D.new()
	cam.fov = 40
	cam.position = Vector3(0, 1.8, 4.3)
	world.add_child(cam)
	cam.current = true
	ui = Ui.root_control(self)
	Sfx.music("music_story")
	if S.has("result"):
		_after_match(S.result)
	elif bool(S.get("quit", false)):
		_chapter_hub()
	else:
		_start_chapter()

func _process(delta: float) -> void:
	if cam:
		cam.look_at(cam_target)
	explore_t += delta
	for m in markers:
		var s := 1.0 + sin(explore_t * 3.0 + m.phase) * 0.15
		m.node.scale = Vector3.ONE * s

func _clear_ui() -> void:
	for c in ui.get_children():
		c.queue_free()

func _set_cast(opp: String) -> void:
	for m in models:
		m.queue_free()
	models.clear()
	for i in 2:
		var m := FruitModel.new()
		world.add_child(m)
		m.build("ameixa" if i == 0 else opp)
		m.position = Vector3(-1.75 if i == 0 else 1.75, 0, 0)
		m.rotation.y = PI / 3.2 if i == 0 else -PI / 3.2
		models.append(m)

func _shot(p: Vector3, t: Vector3, f: float = 40.0, dur: float = 0.8) -> void:
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "position", p, dur)
	tw.tween_property(self, "cam_target", t, dur)
	tw.tween_property(cam, "fov", f, dur)

# ---------- hub de capitulo ----------
func _chapter_hub() -> void:
	_start_chapter()

func _start_chapter() -> void:
	if chapter >= StoryData.CHAPTERS.size():
		chapter = StoryData.CHAPTERS.size() - 1
	var ch: Dictionary = StoryData.CHAPTERS[chapter]
	_set_cast(ch.opp)
	_shot(Vector3(0, 1.8, 4.3), Vector3(0, 1.2, 0), 38.0, 0.1)
	_clear_ui()
	var vb := Ui.panel(ui, Control.PRESET_CENTER, Vector2(800, 280))
	vb.add_child(Ui.lbl(ch.title, 44, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(Ui.lbl("Oponente: %s — %s" % [CharacterDB.CHARS[ch.opp].name, CharacterDB.CHARS[ch.opp].tag], 28, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(row)
	row.add_child(Ui.btn("Começar", func(): _play_dialogue(ch.intro, _explore), Vector2(300, 90)))
	row.add_child(Ui.btn("Menu", func(): Game.go("menu"), Vector2(220, 90)))

# ---------- dialogo ----------
func _play_dialogue(lines: Array, then: Callable) -> void:
	_clear_ui()
	phase = "dialog"
	var box := PanelContainer.new()
	ui.add_child(box)
	box.custom_minimum_size = Vector2(1100, 220)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 20)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var vb := VBoxContainer.new()
	box.add_child(vb)
	var name_l := Ui.lbl("", 28, Ui.AMBER)
	var txt := Ui.lbl("", 32)
	txt.custom_minimum_size = Vector2(0, 110)
	vb.add_child(name_l)
	vb.add_child(txt)
	var nxt := Ui.btn("Próximo ▶", Callable(), Vector2(260, 70))
	nxt.size_flags_horizontal = Control.SIZE_SHRINK_END
	vb.add_child(nxt)
	var skip := Ui.btn("Pular", func():
		advanced.emit(), Vector2(160, 60))
	ui.add_child(skip)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	var skipping := false
	skip.pressed.connect(func(): skipping = true)
	nxt.pressed.connect(func():
		Sfx.play("click")
		advanced.emit())
	for ln in lines:
		if skipping:
			break
		var who: String = ln[0]
		name_l.text = CharacterDB.CHARS[who].name if who != "" else "—"
		txt.text = ln[1]
		txt.visible_ratio = 0.0
		var idx := -1
		if who != "":
			idx = 0 if who == "ameixa" else 1
			if models.size() > 1 and who != StoryData.CHAPTERS[chapter].opp and who != "ameixa":
				idx = -1
		match idx:
			0:
				_shot(Vector3(-0.9, 1.9, 3.4), Vector3(-1.75, 1.55, 0), 40.0, 0.6)
			1:
				_shot(Vector3(0.9, 1.9, 3.4), Vector3(1.75, 1.55, 0), 40.0, 0.6)
			_:
				_shot(Vector3(0, 1.8, 4.3), Vector3(0, 1.2, 0), 38.0, 0.8)
		if idx >= 0 and models.size() > idx:
			models[idx].set_expr("smug" if idx == 1 else "neutral")
			models[idx].speak(0.03 * ln[1].length())
		var tw := create_tween()
		tw.tween_property(txt, "visible_ratio", 1.0, 0.025 * ln[1].length())
		await advanced
		if tw.is_running():
			tw.kill()
		txt.visible_ratio = 1.0
	_clear_ui()
	then.call()

# ---------- exploracao ----------
func _explore() -> void:
	_clear_ui()
	phase = "explore"
	var ch: Dictionary = StoryData.CHAPTERS[chapter]
	for m in models:
		m.visible = false
	for m in markers:
		m.node.queue_free()
	markers.clear()
	var k := [0, 0, 0, 0]
	for cid in ch.clues:
		var c: Dictionary = StoryData.CLUES[cid]
		var sp: int = c.spot
		var node := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.14
		sm.height = 0.28
		node.mesh = sm
		var found: bool = cid in Save.data.story.clues
		node.material_override = Mats.glow(Color("6a7a50") if found else Color("ffcc40"), 0.5 if found else 4.0)
		node.position = Tavern.SPOTS[sp] + Vector3(0.7 * k[sp], 0, 0.0)
		k[sp] += 1
		world.add_child(node)
		var light := OmniLight3D.new()
		light.light_color = Color("ffcc40")
		light.light_energy = 0.0 if found else 1.2
		light.omni_range = 1.8
		node.add_child(light)
		markers.append({"id": cid, "node": node, "phase": randf() * 6.0})
	cam.position = Vector3(0, 1.7, 2.4)
	cam.fov = 70.0
	spot = 0
	_look_spot(0.01)
	var top := PanelContainer.new()
	ui.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 10)
	top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var tv := VBoxContainer.new()
	top.add_child(tv)
	lbl_spot = Ui.lbl("", 32, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_count = Ui.lbl("", 24, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER)
	tv.add_child(lbl_spot)
	tv.add_child(lbl_count)
	var l := Ui.btn("◀", func(): _turn(-1), Vector2(120, 120))
	ui.add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	var r := Ui.btn("▶", func(): _turn(1), Vector2(120, 120))
	ui.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	var go := Ui.btn("Ir para a mesa  ▶", _to_match, Vector2(420, 90))
	ui.add_child(go)
	go.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	var hint := Ui.lbl("Toque nos brilhos dourados para investigar.", 26, Ui.PARCH)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	ui.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 24)
	_refresh_explore()

func _refresh_explore() -> void:
	lbl_spot.text = SPOT_NAMES[spot]
	var ch: Dictionary = StoryData.CHAPTERS[chapter]
	var f := 0
	for cid in ch.clues:
		if cid in Save.data.story.clues:
			f += 1
	lbl_count.text = "Pistas deste capítulo: %d/%d   ·   Total: %d/%d" % [f, ch.clues.size(), Save.data.story.clues.size(), StoryData.CLUES.size()]

func _turn(d: int) -> void:
	Sfx.play("whoosh")
	spot = (spot + d + 4) % 4
	_look_spot(0.6)
	_refresh_explore()

func _look_spot(dur: float) -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "cam_target", Tavern.SPOTS[spot], dur)

func _unhandled_input(event: InputEvent) -> void:
	if phase != "explore" or clue_panel != null:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var vp := get_viewport()
		var pos: Vector2 = event.position
		var best := ""
		var bd := 130.0
		for m in markers:
			var wp: Vector3 = m.node.global_position
			if cam.is_position_behind(wp):
				continue
			var sp := cam.unproject_position(wp)
			var d := sp.distance_to(pos)
			if d < bd:
				bd = d
				best = m.id
		if best != "":
			_open_clue(best)

func _open_clue(id: String) -> void:
	var c: Dictionary = StoryData.CLUES[id]
	var is_new := Save.add_clue(id)
	Sfx.play("good" if is_new else "click")
	var pc := PanelContainer.new()
	ui.add_child(pc)
	clue_panel = pc
	pc.custom_minimum_size = Vector2(840, 360)
	pc.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE, 0)
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	vb.add_child(Ui.lbl(c.title + ("  (nova pista!)" if is_new else ""), 38, Ui.AMBER))
	vb.add_child(Ui.lbl(c.text, 30))
	vb.add_child(Ui.btn("Fechar", func():
		pc.queue_free()
		clue_panel = null
		for m in markers:
			if m.id == id:
				m.node.material_override = Mats.glow(Color("6a7a50"), 0.5)
		_refresh_explore(), Vector2(260, 80)))

# ---------- partida ----------
func _to_match() -> void:
	phase = ""
	var ch: Dictionary = StoryData.CHAPTERS[chapter]
	Game.go("match", {"mode": "historia", "chapter": chapter, "player": "ameixa", "opp": ch.opp, "diff": ch.diff, "cfg": ch.cfg, "hints": ch.get("hints", false)})

func _after_match(res: Dictionary) -> void:
	var ch: Dictionary = StoryData.CHAPTERS[chapter]
	_set_cast(ch.opp)
	if res.won:
		Save.unlock_char(ch.opp)
		if chapter >= StoryData.CHAPTERS.size() - 1:
			_ending_choice()
			return
		_play_dialogue(ch.win, func():
			Save.data.story.chapter = chapter + 1
			Save.save_data()
			chapter += 1
			_start_chapter())
	else:
		_play_dialogue(ch.lose, func():
			var vb := Ui.panel(ui, Control.PRESET_CENTER, Vector2(760, 320))
			vb.add_child(Ui.lbl("Você caiu na Prensa... por enquanto.", 36, Ui.ROT, HORIZONTAL_ALIGNMENT_CENTER))
			vb.add_child(Ui.btn("Tentar de novo", _to_match, Vector2(480, 90)))
			vb.add_child(Ui.btn("Explorar de novo", _explore_again, Vector2(480, 90)))
			if chapter >= StoryData.CHAPTERS.size() - 1:
				vb.add_child(Ui.btn("Aceitar a Colheita (final)", func(): _show_ending("colheita"), Vector2(480, 90)))
			vb.add_child(Ui.btn("Menu", func(): Game.go("menu"), Vector2(480, 90))))

func _explore_again() -> void:
	_clear_ui()
	_explore()

# ---------- finais ----------
func _ending_choice() -> void:
	_clear_ui()
	var ch: Dictionary = StoryData.CHAPTERS[chapter]
	models[1].set_expr("hurt")
	_shot(Vector3(0.9, 1.9, 3.4), Vector3(1.75, 1.55, 0), 40.0, 0.8)
	_play_dialogue([["caroco", "Você... ganhou. A Árvore dorme. Agora a decisão é sua."]], func():
		_clear_ui()
		var clues: int = Save.data.story.clues.size()
		var need := 9
		var vb := Ui.panel(ui, Control.PRESET_CENTER, Vector2(900, 480))
		vb.add_child(Ui.lbl("O que você faz?", 46, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
		var b1 := Ui.btn("Libertar o Pomar  (exige %d pistas; você tem %d)" % [need, clues], func(): _show_ending("pomar"), Vector2(860, 96))
		b1.disabled = clues < need
		b1.add_theme_font_size_override("font_size", 26)
		vb.add_child(b1)
		var b2 := Ui.btn("Assumir o Cesto", func(): _show_ending("anfitria"), Vector2(860, 96))
		vb.add_child(b2)
		var b3 := Ui.btn("Fugir com Ameixinha", func(): _show_ending("fuga"), Vector2(860, 96))
		vb.add_child(b3))

func _show_ending(id: String) -> void:
	_clear_ui()
	Save.add_ending(id)
	Sfx.play("win" if id in ["pomar", "fuga"] else "lose")
	var e: Dictionary = StoryData.ENDINGS[id]
	var rect := ColorRect.new()
	rect.color = Color(0, 0, 0, 0.88)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(rect)
	var vb := Ui.panel(ui, Control.PRESET_CENTER, Vector2(900, 480))
	vb.add_child(Ui.lbl(e.title, 48, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(Ui.lbl(e.text, 30, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(Ui.lbl("Finais vistos: %d/4" % Save.data.story.endings.size(), 24, Color(0.7, 0.65, 0.5), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(Ui.btn("Voltar ao menu", func():
		Save.data.story.chapter = 0
		Save.data.story.started = false
		Save.save_data()
		Game.go("menu"), Vector2(420, 90)))
