extends Node
## Menu principal 3D + todas as telas de configuracao/progresso.

var world: Node3D
var cam: Camera3D
var ui: Control
var content: Control
var showcase: FruitModel
var showcase2: FruitModel
var cam_t := 0.0
var sel := {"player": "ameixa", "opp": "gil", "diff": 1}
var custom := {"hp": 3, "seeds": 6, "rotten": 0.5, "items": 2, "modifiers": true, "first": -1, "pass": true, "ability": true}

func _ready() -> void:
	world = Node3D.new()
	add_child(world)
	Tavern.build(world, {"no_title": true})
	showcase = _model("ameixa", -1.75, PI / 3.2)
	showcase2 = _model("caroco", 1.75, -PI / 3.2)
	showcase2.set_expr("sleepy", 0.0)
	cam = Camera3D.new()
	cam.fov = 40
	world.add_child(cam)
	cam.current = true
	ui = Ui.root_control(self)
	content = Control.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(content)
	Sfx.music("music_menu")
	var page: String = Game.session.get("page", "main")
	_goto(page)

func _model(id: String, x: float, ry: float) -> FruitModel:
	var m := FruitModel.new()
	world.add_child(m)
	m.build(id)
	m.position = Vector3(x, 0, 0)
	m.rotation.y = ry
	return m

func _process(delta: float) -> void:
	cam_t += delta * 0.12
	cam.position = Vector3(sin(cam_t) * 0.8, 1.9, 4.5 + cos(cam_t * 0.7) * 0.2)
	cam.look_at(Vector3(0.5 + sin(cam_t) * 0.2, 1.25, 0))

func _clear() -> void:
	for c in content.get_children():
		c.queue_free()

func _goto(page: String) -> void:
	_clear()
	match page:
		"main": _main()
		"partida": _partida()
		"desafios": _desafios()
		"custom": _custom()
		"personagens": _personagens()
		"conquistas": _conquistas()
		"stats": _stats()
		"config": _config()
		"creditos": _creditos()
		_: _main()

func _sheet(title: String, size: Vector2 = Vector2(900, 620)) -> VBoxContainer:
	var pc := PanelContainer.new()
	content.add_child(pc)
	pc.custom_minimum_size = size
	pc.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE, 0)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	vb.add_child(Ui.lbl(title, 48, Ui.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	return vb

func _scroll(vb: VBoxContainer, h: float) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, h)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(inner)
	return inner

func _back(vb: VBoxContainer) -> void:
	vb.add_child(Ui.btn("Voltar", func(): _goto("main"), Vector2(300, 80)))

func _choice(parent: Control, label: String, opts: Array, current, cb: Callable) -> void:
	var box := VBoxContainer.new()
	parent.add_child(box)
	box.add_child(Ui.lbl(label, 24, Color(0.8, 0.7, 0.5)))
	var row := HFlowContainer.new()
	box.add_child(row)
	var btns: Array = []
	for o in opts:
		var b := Ui.btn(str(o[1]), Callable(), Vector2(150, 70))
		b.toggle_mode = true
		b.button_pressed = o[0] == current
		b.add_theme_font_size_override("font_size", 24)
		var val = o[0]
		b.pressed.connect(func():
			Sfx.play("click")
			for x in btns:
				x.button_pressed = false
			b.button_pressed = true
			cb.call(val))
		row.add_child(b)
		btns.append(b)

# ---------- principal ----------
func _main() -> void:
	var mc := MarginContainer.new()
	content.add_child(mc)
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		mc.add_theme_constant_override("margin_" + side, 28)
	var left := VBoxContainer.new()
	mc.add_child(left)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var t1 := Ui.lbl("CESTO RACHADO", 92, Color("b8e040"))
	t1.autowrap_mode = TextServer.AUTOWRAP_OFF
	t1.add_theme_constant_override("outline_size", 14)
	t1.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	left.add_child(t1)
	var t2 := Ui.lbl("uma partida. uma semente. uma saída.", 26, Color(0.85, 0.8, 0.6))
	t2.autowrap_mode = TextServer.AUTOWRAP_OFF
	t2.add_theme_constant_override("outline_size", 8)
	t2.add_theme_color_override("font_outline_color", Color.BLACK)
	left.add_child(t2)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(spacer)
	var grid := GridContainer.new()
	grid.columns = 3
	left.add_child(grid)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	var sz := Vector2(300, 78)
	if Save.data.story.started:
		grid.add_child(Ui.btn("Continuar história", func(): Game.go("story"), sz))
	grid.add_child(Ui.btn("Novo jogo", _new_game, sz))
	grid.add_child(Ui.btn("Modo Partida", func(): _goto("partida"), sz))
	grid.add_child(Ui.btn("Modo Desafio", func(): _goto("desafios"), sz))
	grid.add_child(Ui.btn("Personalizado", func(): _goto("custom"), sz))
	grid.add_child(Ui.btn("Personagens", func(): _goto("personagens"), sz))
	grid.add_child(Ui.btn("Conquistas", func(): _goto("conquistas"), sz))
	grid.add_child(Ui.btn("Estatísticas", func(): _goto("stats"), sz))
	grid.add_child(Ui.btn("Configurações", func(): _goto("config"), sz))
	grid.add_child(Ui.btn("Créditos", func(): _goto("creditos"), sz))

func _new_game() -> void:
	if Save.data.story.started:
		var vb := _sheet("Novo jogo?", Vector2(760, 330))
		vb.add_child(Ui.lbl("O progresso da história (capítulo e pistas) será reiniciado. Conquistas, estatísticas e personagens são mantidos.", 28, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER))
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_child(row)
		row.add_child(Ui.btn("Sim, recomeçar", _start_new, Vector2(320, 86)))
		row.add_child(Ui.btn("Cancelar", func(): _goto("main"), Vector2(260, 86)))
	else:
		_start_new()

func _start_new() -> void:
	Save.data.story = {"chapter": 0, "clues": [], "endings": Save.data.story.endings, "started": true}
	Save.save_data()
	Game.go("story", {"fresh": true})

# ---------- partida ----------
func _unlocked_list() -> Array:
	var out: Array = []
	for id in CharacterDB.CHARS:
		if Save.is_unlocked(id):
			out.append([id, CharacterDB.CHARS[id].name])
	return out

func _partida() -> void:
	var vb := _sheet("Modo Partida", Vector2(1000, 640))
	var inner := _scroll(vb, 420)
	var ul := _unlocked_list()
	_choice(inner, "Você joga como", ul, sel.player, func(v): sel.player = v)
	_choice(inner, "Oponente", ul, sel.opp, func(v): sel.opp = v)
	_choice(inner, "Dificuldade", [[0, "Fácil"], [1, "Normal"], [2, "Difícil"]], sel.diff, func(v): sel.diff = v)
	var row := HBoxContainer.new()
	vb.add_child(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Ui.btn("Jogar", func():
		if sel.player == sel.opp:
			sel.opp = "gil" if sel.player != "gil" else "mirtila"
		Game.go("match", {"mode": "partida", "player": sel.player, "opp": sel.opp, "diff": sel.diff, "cfg": {"hp": 3, "seeds": 0, "items": 2}}), Vector2(320, 86)))
	row.add_child(Ui.btn("Voltar", func(): _goto("main"), Vector2(260, 86)))

func _custom() -> void:
	var vb := _sheet("Partida Personalizada", Vector2(1000, 660))
	var inner := _scroll(vb, 440)
	var ul := _unlocked_list()
	_choice(inner, "Você joga como", ul, sel.player, func(v): sel.player = v)
	_choice(inner, "Oponente", ul, sel.opp, func(v): sel.opp = v)
	_choice(inner, "Dificuldade da IA", [[0, "Fácil"], [1, "Normal"], [2, "Difícil"]], sel.diff, func(v): sel.diff = v)
	_choice(inner, "Seiva inicial", [[1, "1"], [2, "2"], [3, "3"], [4, "4"], [5, "5"], [6, "6"]], custom.hp, func(v): custom.hp = v)
	_choice(inner, "Sementes por carga", [[0, "Aleatório"], [4, "4"], [6, "6"], [8, "8"], [10, "10"], [12, "12"]], custom.seeds, func(v): custom.seeds = v)
	_choice(inner, "Proporção de podres", [[0.3, "30%"], [0.5, "50%"], [0.65, "65%"]], custom.rotten, func(v): custom.rotten = v)
	_choice(inner, "Itens por carga", [[0, "0"], [1, "1"], [2, "2"], [3, "3"]], custom.items, func(v): custom.items = v)
	_choice(inner, "Modificadores", [[true, "Ligados"], [false, "Desligados"]], custom.modifiers, func(v): custom.modifiers = v)
	_choice(inner, "Quem começa", [[-1, "Sorteio"], [0, "Você"], [1, "Oponente"]], custom.first, func(v): custom.first = v)
	_choice(inner, "Passar a vez", [[true, "Permitido"], [false, "Proibido"]], custom.pass, func(v): custom.pass = v)
	_choice(inner, "Habilidades", [[true, "Ligadas"], [false, "Desligadas"]], custom.ability, func(v): custom.ability = v)
	var row := HBoxContainer.new()
	vb.add_child(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Ui.btn("Jogar", func():
		if sel.player == sel.opp:
			sel.opp = "gil" if sel.player != "gil" else "mirtila"
		var cfg := {"hp": custom.hp, "seeds": custom.seeds, "rotten_pct": custom.rotten, "items": custom.items, "allow_items": custom.items > 0, "modifiers": custom.modifiers, "first": custom.first, "allow_pass": custom.pass, "allow_ability": custom.ability}
		Game.go("match", {"mode": "custom", "player": sel.player, "opp": sel.opp, "diff": sel.diff, "cfg": cfg}), Vector2(320, 86)))
	row.add_child(Ui.btn("Voltar", func(): _goto("main"), Vector2(260, 86)))

# ---------- desafios ----------
func _desafios() -> void:
	var vb := _sheet("Modo Desafio", Vector2(1000, 640))
	var inner := _scroll(vb, 440)
	for ch in StoryData.CHALLENGES:
		var stars: int = int(Save.data.challenges.get(ch.id, 0))
		var b := Ui.btn("%s   %s\n%s" % [ch.name, "★".repeat(stars) + "☆".repeat(3 - stars), ch.desc], Callable(), Vector2(900, 110))
		b.add_theme_font_size_override("font_size", 26)
		var c: Dictionary = ch
		b.pressed.connect(func():
			Sfx.play("click")
			var chain: Array = c.get("chain", [])
			Game.go("match", {"mode": "desafio", "challenge": c.id, "player": "ameixa", "opp": c.opp, "diff": c.diff, "cfg": c.cfg, "chain": chain.slice(1) if not chain.is_empty() else []}))
		inner.add_child(b)
	_back(vb)

# ---------- personagens ----------
func _personagens() -> void:
	var pc := PanelContainer.new()
	content.add_child(pc)
	pc.custom_minimum_size = Vector2(520, 600)
	pc.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE, 24)
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	vb.add_child(Ui.lbl("Personagens", 44, Ui.AMBER))
	var info := Ui.lbl("", 26)
	info.custom_minimum_size = Vector2(0, 220)
	var inner := _scroll(vb, 240)
	for id in CharacterDB.CHARS:
		var d: Dictionary = CharacterDB.CHARS[id]
		var unlocked := Save.is_unlocked(id)
		var b := Ui.btn(d.name if unlocked else "??? (bloqueado)", Callable(), Vector2(460, 66))
		b.disabled = false
		var cid: String = id
		b.pressed.connect(func():
			Sfx.play("click")
			if Save.is_unlocked(cid):
				showcase.queue_free()
				showcase = _model(cid, -1.0, PI / 3.2)
				showcase.position = Vector3(0.2, 0, 0.6)
				showcase.rotation.y = 0.35
				showcase.set_expr("smug")
				showcase.speak(0.5)
				var dd: Dictionary = CharacterDB.CHARS[cid]
				var ab: Dictionary = CharacterDB.ABILITIES[dd.ability]
				info.text = "%s — %s\n%s\nPersonalidade: %s\nHabilidade ★ %s: %s" % [dd.name, dd.tag, dd.bio, dd.personality, ab.name, ab.desc]
			else:
				info.text = _unlock_hint(cid))
		inner.add_child(b)
	vb.add_child(info)
	vb.add_child(Ui.btn("Voltar", func(): _goto("main"), Vector2(300, 76)))
	showcase2.visible = false

func _unlock_hint(id: String) -> String:
	match id:
		"cravo": return "Vença o capítulo 4 da história."
		"breu": return "Vença o capítulo 5 da história."
		"pimenta": return "Vença 3 partidas seguidas."
		"caroco": return "Alcance qualquer final da história."
	return "Bloqueado."

# ---------- conquistas ----------
func _conquistas() -> void:
	var vb := _sheet("Conquistas  (%d/%d)" % [Save.data.achievements.size(), Achievements.LIST.size()], Vector2(1000, 650))
	var inner := _scroll(vb, 460)
	var cats: Dictionary = {}
	for id in Achievements.LIST:
		var a: Dictionary = Achievements.LIST[id]
		if not cats.has(a.cat):
			cats[a.cat] = []
		cats[a.cat].append(id)
	for cat in cats:
		inner.add_child(Ui.lbl(cat, 30, Ui.AMBER))
		for id in cats[cat]:
			var a: Dictionary = Achievements.LIST[id]
			var got := Save.has_ach(id)
			var secret: bool = a.get("secret", false) and not got
			var l := Ui.lbl(("✔ " if got else "✖ ") + (a.name if not secret else "???") + "\n    " + (a.desc if not secret else "Conquista secreta."), 24, Ui.SAP if got else Color(0.55, 0.5, 0.42))
			inner.add_child(l)
	_back(vb)

# ---------- estatisticas ----------
func _stats() -> void:
	var vb := _sheet("Estatísticas", Vector2(1000, 650))
	var inner := _scroll(vb, 460)
	var s: Dictionary = Save.data.stats
	var mins := int(s.play_seconds) / 60
	inner.add_child(Ui.lbl("Partidas: %d   Vitórias: %d   Derrotas: %d\nSequência atual: %d   Melhor sequência: %d\nSementes mordidas: %d   Ofertas: %d   Passes: %d\nPodres comidas: %d   Itens usados: %d   Habilidades: %d\nDano causado: %d   Dano sofrido: %d\nDesafios concluídos: %d   Vitórias no Difícil: %d\nTempo de jogo: %d min\nPistas: %d/%d   Finais vistos: %d/4" % [s.matches, s.wins, s.losses, s.streak, s.best_streak, s.seeds_bitten, s.offers, s.passes, s.rotten_eaten, s.items_used, s.abilities_used, s.damage_dealt, s.damage_taken, s.challenges_done, s.hard_wins, mins, Save.data.story.clues.size(), StoryData.CLUES.size(), Save.data.story.endings.size()], 26))
	inner.add_child(Ui.lbl("Histórico recente", 32, Ui.AMBER))
	var n := 0
	for h in Save.data.history:
		if n >= 12:
			break
		n += 1
		var who: String = CharacterDB.CHARS.get(h.opp, {"name": h.opp}).name
		inner.add_child(Ui.lbl("%s  vs %s  ·  %s  ·  %d turnos" % ["VITÓRIA" if h.won else "derrota", who, h.mode, h.turns], 24, Ui.SAP if h.won else Ui.ROT))
	_back(vb)

# ---------- config ----------
func _config() -> void:
	var vb := _sheet("Configurações", Vector2(1000, 650))
	var inner := _scroll(vb, 460)
	var s: Dictionary = Save.data.settings
	for pair in [["Música", "music"], ["Efeitos", "sfx"]]:
		inner.add_child(Ui.lbl(pair[0], 26))
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(s[pair[1]])
		sl.custom_minimum_size = Vector2(0, 56)
		var key: String = pair[1]
		sl.value_changed.connect(func(v):
			Save.data.settings[key] = v
			Sfx.apply_settings())
		sl.drag_ended.connect(func(_c): Save.save_data())
		inner.add_child(sl)
	_choice(inner, "Qualidade de sombras", [[0, "Desligadas"], [1, "Média"], [2, "Alta"]], int(s.shadows), func(v):
		Save.data.settings.shadows = v
		Save.save_data())
	_choice(inner, "Limite de FPS", [[30, "30"], [60, "60"], [0, "Livre"]], int(s.fps), func(v):
		Save.data.settings.fps = v
		Game.apply_settings()
		Save.save_data())
	_choice(inner, "Suavização (MSAA)", [[0, "Off"], [1, "2x"], [2, "4x"]], int(s.msaa), func(v):
		Save.data.settings.msaa = v
		Game.apply_settings()
		Save.save_data())
	_choice(inner, "Tremor de câmera", [[true, "Ligado"], [false, "Desligado"]], bool(s.shake), func(v):
		Save.data.settings.shake = v
		Save.save_data())
	inner.add_child(Ui.lbl("As sombras e o MSAA são aplicados ao reabrir uma cena.", 20, Color(0.6, 0.55, 0.45)))
	inner.add_child(Ui.btn("Apagar todo o progresso", func():
		Save.reset_all()
		_goto("config"), Vector2(480, 76)))
	_back(vb)

func _creditos() -> void:
	var vb := _sheet("Créditos", Vector2(900, 560))
	vb.add_child(Ui.lbl("CESTO RACHADO\n\nJogo original em Godot 4 / GDScript.\nModelos 3D, texturas, áudio e animações gerados proceduralmente por código.\n\nInspirado apenas na ideia geral de partidas de risco em mesa — sem reutilizar personagens, nomes, arte ou regras de outros jogos.\n\nObrigado por jogar.", 28, Ui.PARCH, HORIZONTAL_ALIGNMENT_CENTER))
	_back(vb)
