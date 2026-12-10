class_name MatchLogic
extends RefCounted
## Regras puras da partida (sem visual). Jogador 0 = humano, 1 = oponente.
## Todo resultado vem de um RandomNumberGenerator proprio, independente das animacoes.

const ITEMS = {
	"lupa": {"name": "Lupa de Cristal", "desc": "Revela a próxima semente."},
	"sal": {"name": "Pitada de Sal", "desc": "Descarta a próxima semente."},
	"tempero": {"name": "Pimenta Fantasma", "desc": "A próxima semente podre causa +1 de dano."},
	"mel": {"name": "Gota de Mel", "desc": "Recupera 1 de Seiva."},
	"algemas": {"name": "Cipó Atado", "desc": "O oponente perde o próximo turno."},
}
const MODIFIERS = {
	"nenhum": "Sem modificadores.",
	"pesada": "Podridão Pesada: sementes podres causam +1 de dano.",
	"doce": "Safra Doce: morder uma semente sã cura 1 de Seiva.",
	"cega": "Névoa Cega: itens e habilidades desativados nesta carga.",
	"fartura": "Cesto Farto: todos recebem 1 item extra.",
	"espelho": "Espelho Podre: 1/3 de chance de a oferta voltar para quem ofereceu.",
}

var rng := RandomNumberGenerator.new()
var cfg: Dictionary = {}
var hp: Array = [3, 3]
var max_hp := 3
var cup: Array = []
var turn := 0
var items: Array = [[], []]
var known: Array = [-1, -1]
var passes: Array = [0, 0]
var skip: Array = [false, false]
var shield: Array = [false, false]
var spiced := false
var modifier := "nenhum"
var modifier_hidden := false
var abil: Array = ["", ""]
var winner := -1
var reload_no := 0
var turn_no := 0
var events: Array = []
var st: Dictionary = {}

func setup(c: Dictionary, abilities: Array, hp_override: Array = []) -> void:
	cfg = {"hp": 3, "seeds": 6, "rotten_pct": 0.5, "items": 2, "allow_items": true, "allow_ability": true, "allow_pass": true, "max_pass": 2, "modifiers": true, "forced_modifier": "", "first": -1, "seed": 0}
	cfg.merge(c, true)
	if int(cfg.seed) != 0:
		rng.seed = int(cfg.seed)
	else:
		rng.randomize()
	max_hp = int(cfg.hp)
	hp = [max_hp, max_hp]
	if hp_override.size() == 2:
		hp = [mini(max_hp, int(hp_override[0])), maxi(1, int(hp_override[1]))]
	abil = abilities.duplicate()
	st = {"rotten_eaten": [0, 0], "bites": [0, 0], "offers": [0, 0], "passes": [0, 0], "items_used": [0, 0], "abilities": [0, 0], "damage_dealt": [0, 0], "mirror_hits": [0, 0]}
	turn = int(cfg.first) if int(cfg.first) >= 0 else rng.randi_range(0, 1)
	_reload()
	_emit("turn", {"p": turn})

func _emit(k: String, d: Dictionary = {}) -> void:
	d["k"] = k
	events.append(d)

func take_events() -> Array:
	var e := events
	events = []
	return e

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func counts() -> Array:
	var r := 0
	for s in cup:
		r += int(s)
	return [cup.size() - r, r]

func _reload() -> void:
	reload_no += 1
	var n: int = int(cfg.seeds) if int(cfg.seeds) > 0 else rng.randi_range(4, 8)
	var r := clampi(roundi(n * float(cfg.rotten_pct) + rng.randf_range(-0.7, 0.7)), 1, n - 1)
	cup = []
	for i in n:
		cup.append(1 if i < r else 0)
	_shuffle(cup)
	known = [-1, -1]
	spiced = false
	passes = [0, 0]
	_ab_reload_used = [false, false]
	var keys := MODIFIERS.keys()
	keys.erase("nenhum")
	modifier = "nenhum"
	modifier_hidden = false
	if str(cfg.forced_modifier) != "":
		modifier = str(cfg.forced_modifier)
	elif bool(cfg.modifiers) and rng.randf() < 0.45:
		modifier = keys[rng.randi_range(0, keys.size() - 1)]
		modifier_hidden = rng.randf() < 0.3
	if not bool(cfg.allow_items):
		modifier = "nenhum" if modifier == "cega" else modifier
	if modifier != "cega" and bool(cfg.allow_items):
		for p in 2:
			var cnt: int = int(cfg.items) + (1 if modifier == "fartura" else 0)
			for i in cnt:
				if items[p].size() < 4:
					items[p].append(ITEMS.keys()[rng.randi_range(0, ITEMS.size() - 1)])
	_emit("reload", {"n": n, "rotten": r, "healthy": n - r, "modifier": "?" if modifier_hidden else modifier, "reload_no": reload_no})

var _ab_reload_used: Array = [false, false]
var _ab_match_used: Array = [false, false]

func ability_ready(p: int) -> bool:
	if abil[p] == "" or not bool(cfg.allow_ability) or modifier == "cega":
		return false
	if CharacterDB.ABILITIES[abil[p]].per == "match":
		return not _ab_match_used[p]
	return not _ab_reload_used[p]

func can_pass(p: int) -> bool:
	if p == 0 and not bool(cfg.allow_pass):
		return false
	return int(passes[p]) < int(cfg.max_pass)

func items_allowed() -> bool:
	return bool(cfg.allow_items) and modifier != "cega"

func legal(p: int) -> Array:
	var out: Array = []
	if cup.is_empty() or winner != -1:
		return out
	out.append({"t": "bite"})
	out.append({"t": "offer"})
	if can_pass(p):
		out.append({"t": "pass"})
	if items_allowed():
		for i in items[p].size():
			out.append({"t": "item", "idx": i, "id": items[p][i]})
	if ability_ready(p):
		out.append({"t": "ability"})
	return out

func do(p: int, a: Dictionary) -> bool:
	if winner != -1 or p != turn or cup.is_empty():
		return false
	var legal_ok := false
	for l in legal(p):
		if l.t == a.t and (a.t != "item" or int(l.idx) == int(a.get("idx", -1))):
			legal_ok = true
			break
	if not legal_ok:
		return false
	match a.t:
		"bite":
			_bite(p)
		"offer":
			_offer(p)
		"pass":
			_pass(p)
		"item":
			_use_item(p, int(a.idx))
		"ability":
			_use_ability(p)
	_post()
	return true

func _draw() -> int:
	known = [-1, -1]
	return int(cup.pop_front())

func _eat(target: int, src: int, s: int, mirrored: bool = false) -> int:
	var dmg := 0
	if s == 1:
		dmg = 1
		if spiced:
			dmg += 1
			spiced = false
		if modifier == "pesada":
			dmg += 1
		if shield[target]:
			shield[target] = false
			dmg = 0
			_emit("shield_block", {"p": target})
		hp[target] = maxi(0, int(hp[target]) - dmg)
		st.rotten_eaten[target] += 1
		if dmg > 0:
			st.damage_dealt[1 - target] += dmg
		if modifier_hidden:
			modifier_hidden = false
			_emit("modifier_reveal", {"modifier": modifier})
	elif modifier == "doce" and target == src:
		hp[target] = mini(max_hp, int(hp[target]) + 1)
		_emit("heal", {"p": target, "amount": 1})
	_emit("eat", {"target": target, "src": src, "seed": s, "dmg": dmg, "mirrored": mirrored})
	return dmg

func _bite(p: int) -> void:
	st.bites[p] += 1
	var s := _draw()
	_eat(p, p, s)
	if hp[p] > 0 and s == 0:
		_emit("extra_turn", {"p": p})
	else:
		_end_turn()

func _offer(p: int) -> void:
	st.offers[p] += 1
	var s := _draw()
	var target := 1 - p
	var mirrored := false
	if modifier == "espelho" and rng.randf() < 0.34:
		target = p
		mirrored = true
		st.mirror_hits[p] += 1
	_eat(target, p, s, mirrored)
	_end_turn()

func _pass(p: int) -> void:
	passes[p] += 1
	st.passes[p] += 1
	_emit("pass", {"p": p})
	_end_turn()

func _end_turn() -> void:
	turn_no += 1
	var nxt := 1 - turn
	if skip[nxt]:
		skip[nxt] = false
		_emit("skipped", {"p": nxt})
	else:
		turn = nxt
	_emit("turn", {"p": turn})

func _use_item(p: int, idx: int) -> void:
	var id: String = items[p][idx]
	items[p].remove_at(idx)
	st.items_used[p] += 1
	_emit("item", {"p": p, "id": id})
	match id:
		"lupa":
			known[p] = int(cup[0])
			_emit("peek", {"p": p, "seed": int(cup[0])})
		"sal":
			var s := int(cup.pop_front())
			known = [-1, -1]
			_emit("discard", {"p": p, "seed": s})
		"tempero":
			spiced = true
		"mel":
			hp[p] = mini(max_hp, int(hp[p]) + 1)
			_emit("heal", {"p": p, "amount": 1})
		"algemas":
			skip[1 - p] = true

func _use_ability(p: int) -> void:
	var id: String = abil[p]
	st.abilities[p] += 1
	if CharacterDB.ABILITIES[id].per == "match":
		_ab_match_used[p] = true
	else:
		_ab_reload_used[p] = true
	_emit("ability", {"p": p, "id": id})
	match id:
		"abraco":
			hp[p] = mini(max_hp, int(hp[p]) + 1)
			_emit("heal", {"p": p, "amount": 1})
		"descarte":
			var s := int(cup.pop_front())
			known = [-1, -1]
			_emit("discard", {"p": p, "seed": s})
		"instinto":
			known[p] = int(cup[0])
			_emit("peek", {"p": p, "seed": int(cup[0])})
		"embaralhar":
			_shuffle(cup)
			known = [-1, -1]
			_emit("shuffle", {"p": p})
		"veu":
			shield[p] = true
		"sorte":
			cup[0] = 1 if rng.randf() < 0.5 else 0
			known = [-1, -1]
			_emit("shuffle", {"p": p})

func _post() -> void:
	for p in 2:
		if hp[p] <= 0 and winner == -1:
			winner = 1 - p
			_emit("win", {"p": winner})
	if winner == -1 and cup.is_empty():
		_reload()
