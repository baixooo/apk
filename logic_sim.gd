extends SceneTree
## godot --headless --path . -s tests/logic_sim.gd
func _init() -> void:
	var wins := [0, 0]
	var total_turns := 0
	var N := 3000
	var errors := 0
	var per_char := {}
	for cid in ["gil", "mirtila", "tiberio", "cravo", "breu", "pimenta", "caroco"]:
		per_char[cid] = [0, 0]
	for i in N:
		var cid: String = per_char.keys()[i % per_char.size()]
		var m := MatchLogic.new()
		var prof: Dictionary = CharacterDB.CHARS[cid].ai
		var p_prof: Dictionary = CharacterDB.CHARS["ameixa"].ai
		m.setup({"seed": 1000 + i}, ["instinto", CharacterDB.CHARS[cid].ability])
		var mem := {"player_aggr": 0.5}
		var guard := 0
		while m.winner == -1 and guard < 400:
			guard += 1
			var who := m.turn
			var a: Dictionary = FruitAI.decide(m, who, p_prof if who == 0 else prof, 1, mem)
			if not m.do(who, a):
				errors += 1
				print("ILLEGAL: ", a, " turn=", who)
				break
			m.take_events()
		if m.winner == -1:
			errors += 1
			print("NO WINNER", guard)
		else:
			wins[m.winner] += 1
			per_char[cid][m.winner] += 1
			total_turns += m.turn_no
	print("partidas=", N, " vit_jogador_ia=", wins[0], " vit_oponente=", wins[1], " turnos_medios=", float(total_turns) / N, " erros=", errors)
	for k in per_char:
		print(k, " jogador:", per_char[k][0], " oponente:", per_char[k][1])
	quit(1 if errors > 0 else 0)
