extends Node
## Autoload: salvamento persistente (JSON em user://), estatisticas, historico, conquistas.

signal achievement_unlocked(id: String)
const PATH = "user://cesto_rachado_save.json"
var data: Dictionary = {}

func _default() -> Dictionary:
	return {
		"version": 1,
		"unlocked_chars": ["ameixa", "gil", "mirtila", "tiberio"],
		"achievements": {},
		"stats": {"matches": 0, "wins": 0, "losses": 0, "streak": 0, "best_streak": 0, "rotten_eaten": 0, "seeds_bitten": 0, "offers": 0, "passes": 0, "items_used": 0, "abilities_used": 0, "damage_dealt": 0, "damage_taken": 0, "play_seconds": 0, "challenges_done": 0, "hard_wins": 0},
		"history": [],
		"story": {"chapter": 0, "clues": [], "endings": [], "started": false},
		"challenges": {},
		"settings": {"music": 0.7, "sfx": 0.9, "shadows": 2, "fps": 60, "shake": true, "msaa": 1},
	}

func _ready() -> void:
	load_data()

func _merge(def: Dictionary, got: Dictionary) -> Dictionary:
	var out := def.duplicate(true)
	for k in got:
		if def.has(k) and def[k] is Dictionary and got[k] is Dictionary:
			out[k] = _merge(def[k], got[k])
		else:
			out[k] = got[k]
	return out

func load_data() -> void:
	data = _default()
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				data = _merge(data, parsed)

func save_data() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func reset_all() -> void:
	data = _default()
	save_data()

func is_unlocked(id: String) -> bool:
	return id in data.unlocked_chars

func unlock_char(id: String) -> void:
	if not is_unlocked(id):
		data.unlocked_chars.append(id)
		save_data()

func has_ach(id: String) -> bool:
	return data.achievements.has(id)

func unlock(id: String) -> void:
	if data.achievements.has(id) or not Achievements.LIST.has(id):
		return
	data.achievements[id] = int(Time.get_unix_time_from_system())
	var a: Dictionary = Achievements.LIST[id]
	if a.has("unlock_char"):
		unlock_char(a.unlock_char)
	save_data()
	achievement_unlocked.emit(id)

func add_clue(id: String) -> bool:
	if id in data.story.clues:
		return false
	data.story.clues.append(id)
	save_data()
	_check_story_ach()
	return true

func add_ending(id: String) -> void:
	if id not in data.story.endings:
		data.story.endings.append(id)
	unlock("ending_" + id)
	unlock_char("caroco")
	if data.story.endings.size() >= 4:
		unlock("all_endings")
	unlock("any_ending")
	save_data()

func _check_story_ach() -> void:
	var n: int = data.story.clues.size()
	if n >= 1:
		unlock("clue_1")
	if n >= 6:
		unlock("clue_6")
	if n >= StoryData.CLUES.size():
		unlock("clue_all")

func complete_challenge(id: String, stars: int) -> void:
	var prev: int = int(data.challenges.get(id, 0))
	if stars > prev:
		data.challenges[id] = stars
	data.stats.challenges_done = data.challenges.size()
	unlock("challenge_1")
	if data.challenges.size() >= StoryData.CHALLENGES.size():
		unlock("challenge_all")
	save_data()

func record_match(r: Dictionary) -> void:
	var s: Dictionary = data.stats
	var st: Dictionary = r.st
	s.matches += 1
	s.rotten_eaten += int(st.rotten_eaten[0])
	s.seeds_bitten += int(st.bites[0])
	s.offers += int(st.offers[0])
	s.passes += int(st.passes[0])
	s.items_used += int(st.items_used[0])
	s.abilities_used += int(st.abilities[0])
	s.damage_dealt += int(st.damage_dealt[0])
	s.damage_taken += int(st.damage_dealt[1])
	if r.won:
		s.wins += 1
		s.streak += 1
		s.best_streak = maxi(int(s.best_streak), int(s.streak))
		if int(r.diff) >= 2:
			s.hard_wins += 1
	else:
		s.losses += 1
		s.streak = 0
	data.history.push_front({"won": r.won, "mode": r.mode, "player": r.player, "opp": r.opp, "diff": r.diff, "hp_left": r.hp_left, "turns": r.turns, "time": int(Time.get_unix_time_from_system())})
	while data.history.size() > 40:
		data.history.pop_back()
	_check_match_ach(r)
	save_data()

func _check_match_ach(r: Dictionary) -> void:
	var s: Dictionary = data.stats
	var st: Dictionary = r.st
	unlock("first_match")
	if r.won:
		unlock("first_win")
		if int(r.hp_left) == 1:
			unlock("one_hp")
		if int(st.damage_dealt[1]) == 0:
			unlock("no_damage")
		if int(st.passes[0]) >= 2:
			unlock("patient")
		if int(r.diff) >= 2:
			unlock("hard_win")
		if int(st.offers[0]) == 0 and int(st.items_used[0]) == 0:
			unlock("pacifist")
	if s.streak >= 3:
		unlock("streak_3")
	if s.streak >= 5:
		unlock("streak_5")
	if s.wins >= 10:
		unlock("wins_10")
	if s.rotten_eaten >= 10:
		unlock("rotten_10")
	if s.items_used >= 20:
		unlock("items_20")
	if s.abilities_used >= 10:
		unlock("ability_10")
	if bool(r.get("mirror_survived", false)):
		unlock("mirror")
	if data.unlocked_chars.size() >= CharacterDB.CHARS.size():
		unlock("full_cast")
