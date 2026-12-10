class_name FruitAI
extends RefCounted
## IA com personalidade: avalia risco com as contagens publicas (+ o que o proprio jogador sabe),
## reage ao padrao do adversario (mem) e erra conforme a dificuldade.

static func _has_item(m: MatchLogic, p: int, id: String) -> int:
	if not m.items_allowed():
		return -1
	return m.items[p].find(id)

static func decide(m: MatchLogic, p: int, prof: Dictionary, diff: int, mem: Dictionary) -> Dictionary:
	var o := 1 - p
	var rng := m.rng
	var c := m.counts()
	var total: int = c[0] + c[1]
	var pr := float(c[1]) / maxf(1.0, float(total))
	var kn: int = m.known[p]
	if kn != -1:
		pr = float(kn)
	var noise: float = [0.35, 0.12, 0.0][clampi(diff, 0, 2)]
	var player_aggr: float = float(mem.get("player_aggr", 0.5))
	var aggr: float = clampf(float(prof.aggression) + float(prof.adapt) * (player_aggr - 0.5) * 0.8, 0.0, 1.2)
	var risk: float = clampf(float(prof.risk) - float(prof.adapt) * (player_aggr - 0.5) * 0.4, 0.0, 1.0)
	var dmg := 1 + (1 if m.modifier == "pesada" else 0) + (1 if m.spiced else 0)
	var emote := "neutral"
	var legal := m.legal(p)
	var can_pass := false
	for l in legal:
		if l.t == "pass":
			can_pass = true

	# caos: ocasionalmente age por impulso
	if rng.randf() < float(prof.chaos) + (0.1 if diff == 0 else 0.0):
		var basic: Array = []
		for l in legal:
			if l.t != "ability":
				basic.append(l)
		var pick: Dictionary = basic[rng.randi_range(0, basic.size() - 1)]
		pick = pick.duplicate()
		pick["emote"] = "smug"
		return pick

	# cura
	if int(m.hp[p]) <= 1 and _has_item(m, p, "mel") >= 0 and rng.randf() < 0.9:
		return {"t": "item", "idx": _has_item(m, p, "mel"), "emote": "scared"}
	if int(m.hp[p]) <= 1 and m.abil[p] == "abraco" and m.ability_ready(p):
		return {"t": "ability", "emote": "scared"}
	# informacao
	if kn == -1:
		var li := _has_item(m, p, "lupa")
		if li >= 0 and rng.randf() < float(prof.item_use) + 0.2:
			return {"t": "item", "idx": li, "emote": "smug"}
		if m.abil[p] == "instinto" and m.ability_ready(p) and rng.randf() < float(prof.item_use) + 0.2:
			return {"t": "ability", "emote": "smug"}
	# conhecimento da proxima semente
	if kn == 1:
		var si := _has_item(m, p, "sal")
		if si >= 0 and rng.randf() < 0.75:
			return {"t": "item", "idx": si, "emote": "smug"}
		if m.abil[p] == "descarte" and m.ability_ready(p) and rng.randf() < 0.8:
			return {"t": "ability", "emote": "smug"}
		var ti := _has_item(m, p, "tempero")
		if ti >= 0 and not m.spiced and rng.randf() < aggr:
			return {"t": "item", "idx": ti, "emote": "smug"}
		return {"t": "offer", "emote": "smug"}
	if kn == 0:
		return {"t": "bite", "emote": "smug"}
	# itens ofensivos / defensivos sem informacao
	var ai_ := _has_item(m, p, "algemas")
	if ai_ >= 0 and pr > 0.4 and rng.randf() < float(prof.item_use):
		return {"t": "item", "idx": ai_, "emote": "smug"}
	var ti2 := _has_item(m, p, "tempero")
	if ti2 >= 0 and not m.spiced and pr > 0.5 and rng.randf() < aggr:
		return {"t": "item", "idx": ti2, "emote": "smug"}
	if m.abil[p] == "veu" and m.ability_ready(p) and rng.randf() < 0.5:
		return {"t": "ability", "emote": "neutral"}
	if m.abil[p] == "embaralhar" and m.ability_ready(p) and int(m.known[o]) != -1:
		return {"t": "ability", "emote": "smug"}
	if m.abil[p] == "sorte" and m.ability_ready(p) and pr > 0.55 and rng.randf() < 0.6:
		return {"t": "ability", "emote": "smug"}
	var si2 := _has_item(m, p, "sal")
	if si2 >= 0 and pr > 0.55 and rng.randf() < float(prof.item_use):
		return {"t": "item", "idx": si2, "emote": "scared"}

	# valor esperado
	var lethal_self: bool = int(m.hp[p]) <= dmg and not m.shield[p]
	var lethal_opp: bool = int(m.hp[o]) <= dmg
	var ev_bite := (1.0 - pr) * 0.9 - pr * float(dmg) * (1.0 + (1.0 - risk))
	if lethal_self:
		ev_bite -= pr * (2.5 + (1.0 - risk) * 2.0)
	var ev_offer := pr * float(dmg) * (1.0 + aggr) - (1.0 - pr) * 0.35
	if lethal_opp:
		ev_offer += pr * 2.5
	if m.modifier == "espelho":
		ev_offer = ev_offer * 0.66 + 0.34 * (-pr * float(dmg) * (1.0 + (1.0 - risk)))
	var ev_pass := -99.0
	if can_pass:
		ev_pass = -0.15 + float(prof.pass_bias) + (0.35 if pr > 0.5 and lethal_self else 0.0)
	ev_bite += rng.randf_range(-noise, noise) * 3.0
	ev_offer += rng.randf_range(-noise, noise) * 3.0
	ev_pass += rng.randf_range(-noise, noise) * 3.0
	if pr > 0.55:
		emote = "scared" if float(prof.risk) < 0.4 else "smug"
	elif pr < 0.35:
		emote = "smug"
	if ev_pass > ev_bite and ev_pass > ev_offer:
		return {"t": "pass", "emote": emote}
	if ev_offer > ev_bite:
		return {"t": "offer", "emote": emote}
	return {"t": "bite", "emote": emote}
