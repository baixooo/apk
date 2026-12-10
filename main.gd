extends Node
## Ponto de entrada. Variaveis de ambiente de desenvolvimento: CESTO_TEST (cena), CESTO_SHOT (arquivo:segundos).

func _ready() -> void:
	Game.start(self)
	var test := OS.get_environment("CESTO_TEST")
	if test != "":
		Engine.time_scale = float(OS.get_environment("CESTO_SPEED")) if OS.get_environment("CESTO_SPEED") != "" else 1.0
		var parts := test.split(":")
		var params := {}
		match parts[0]:
			"match":
				params = {"mode": "partida", "player": "ameixa", "opp": parts[1] if parts.size() > 1 else "gil", "diff": 1, "cfg": {}, "autoplay": OS.get_environment("CESTO_AUTOPLAY") == "1"}
			"story":
				params = {}
			"challenge":
				var c: Dictionary = StoryData.CHALLENGES[int(parts[1])]
				var chain: Array = c.get("chain", [])
				params = {"mode": "desafio", "challenge": c.id, "player": "ameixa", "opp": c.opp, "diff": c.diff, "cfg": c.cfg, "chain": chain.slice(1) if not chain.is_empty() else [], "autoplay": true}
				parts = ["match"]
			"custom":
				params = {"mode": "custom", "player": "pimenta", "opp": "breu", "diff": 2, "cfg": {"hp": 6, "seeds": 12, "rotten_pct": 0.65, "items": 3, "modifiers": true, "first": 1, "allow_pass": false}, "autoplay": true}
				parts = ["match"]
		Game.go(parts[0], params)
	var shot := OS.get_environment("CESTO_SHOT")
	if shot != "":
		var sp := shot.split("@")
		for item in sp.slice(1):
			var pair := item.split("=")
			await get_tree().create_timer(float(pair[1]), true, false, true).timeout
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("/home/claude/%s.png" % pair[0])
				print("PERF draw_calls=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " objetos=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME), " primitivas=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " mem_textura_MB=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576, " mem_buffers_MB=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576)
		get_tree().quit()
