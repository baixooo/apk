extends SceneTree
## godot --headless --path . -s tests/story_flow.gd   (simula a campanha inteira)
var fails := 0
var G: Node
var SV: Node

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FALHA ") + msg)
	if not cond:
		fails += 1

func pump(n: int = 3) -> void:
	for i in n:
		await process_frame

func skip_dialogue(st: Node) -> void:
	for i in 12:
		st.advanced.emit()
		await create_timer(0.05).timeout

func _init() -> void:
	Engine.time_scale = 10.0
	await pump()
	G = get_root().get_node("Game")
	SV = get_root().get_node("Save")
	var root := Node.new()
	get_root().add_child(root)
	G.root = root
	SV.reset_all()
	SV.data.story.started = true
	for ch in 6:
		G.go("story")
		await pump(4)
		var st: Node = G.current
		check(st.chapter == ch, "capitulo %d carregado" % (ch + 1))
		st._play_dialogue(StoryData.CHAPTERS[ch].intro, st._explore)
		await skip_dialogue(st)
		check(st.phase == "explore", "exploracao aberta no cap %d" % (ch + 1))
		for cid in StoryData.CHAPTERS[ch].clues:
			st._open_clue(cid)
			st.clue_panel.queue_free()
			st.clue_panel = null
		var before: int = SV.data.story.chapter
		var res := {"won": true, "mode": "historia", "player": "ameixa", "opp": StoryData.CHAPTERS[ch].opp, "diff": 1, "hp_left": 2, "turns": 5, "st": {"rotten_eaten": [1, 1], "bites": [1, 1], "offers": [1, 1], "passes": [0, 0], "items_used": [0, 0], "abilities": [0, 0], "damage_dealt": [1, 2]}}
		SV.record_match(res)
		G.go("story", {"result": res})
		await pump(4)
		st = G.current
		if ch < 5:
			await skip_dialogue(st)
			check(SV.data.story.chapter == before + 1, "avancou para cap %d" % (ch + 2))
	check(SV.data.story.clues.size() == StoryData.CLUES.size(), "todas as 12 pistas coletadas: %d" % SV.data.story.clues.size())
	var st2: Node = G.current
	await skip_dialogue(st2)
	for e in ["pomar", "anfitria", "fuga", "colheita"]:
		st2._show_ending(e)
		await pump()
	check(SV.data.story.endings.size() == 4, "4 finais registrados")
	check(SV.has_ach("all_endings"), "conquista Todas as Estacoes")
	check(SV.has_ach("clue_all"), "conquista Arqueologa")
	check(SV.is_unlocked("caroco") and SV.is_unlocked("breu") and SV.is_unlocked("cravo"), "personagens desbloqueados")
	# menu e subtelas
	for page in ["main", "partida", "desafios", "custom", "personagens", "conquistas", "stats", "config", "creditos"]:
		G.go("menu", {"page": page})
		await pump(3)
		check(is_instance_valid(G.current), "menu/" + page)
	# persistencia
	SV.save_data()
	var before_n: int = SV.data.stats.matches
	SV.load_data()
	check(SV.data.stats.matches == before_n, "salvamento recarregado")
	SV.reset_all()
	print("FALHAS=", fails)
	quit(1 if fails > 0 else 0)
