extends Node
## Autoload: roteador de cenas, toasts de conquistas e utilitarios globais.

var root: Node
var current: Node
var session: Dictionary = {}
var toast_layer: CanvasLayer
var toast_box: VBoxContainer
var _toast_busy := false
var _toast_queue: Array = []
var _play_clock := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	toast_layer = CanvasLayer.new()
	toast_layer.layer = 100
	add_child(toast_layer)
	Save.achievement_unlocked.connect(_on_achievement)
	get_tree().set_quit_on_go_back(false)
	apply_settings()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and current and is_instance_valid(current):
		if current.name == "match":
			current._pause()
		elif current.name != "menu":
			go("menu")

func _process(delta: float) -> void:
	_play_clock += delta
	if _play_clock >= 10.0:
		Save.data.stats.play_seconds += int(_play_clock)
		_play_clock = 0.0

func start(r: Node) -> void:
	root = r
	go("menu")

func go(scene_name: String, params: Dictionary = {}) -> void:
	session = params
	get_tree().paused = false
	if current and is_instance_valid(current):
		current.queue_free()
	var script = load("res://scripts/scenes/%s.gd" % scene_name)
	current = script.new()
	current.name = scene_name
	root.add_child(current)

func wait(sec: float) -> Signal:
	return get_tree().create_timer(sec).timeout

func apply_settings() -> void:
	var s: Dictionary = Save.data.settings
	Engine.max_fps = int(s.fps)
	Sfx.apply_settings()
	if get_viewport():
		get_viewport().msaa_3d = int(s.msaa) as Viewport.MSAA

func _on_achievement(id: String) -> void:
	_toast_queue.append(id)
	if not _toast_busy:
		_run_toasts()

func _run_toasts() -> void:
	_toast_busy = true
	while not _toast_queue.is_empty():
		var id: String = _toast_queue.pop_front()
		var a: Dictionary = Achievements.LIST[id]
		var pc := PanelContainer.new()
		pc.theme = Ui.make_theme()
		var vb := VBoxContainer.new()
		pc.add_child(vb)
		vb.add_child(Ui.lbl("Conquista desbloqueada!", 22, Ui.AMBER))
		vb.add_child(Ui.lbl(a.name, 32, Ui.PARCH))
		vb.add_child(Ui.lbl(a.desc, 20, Color(0.8, 0.75, 0.6)))
		toast_layer.add_child(pc)
		pc.set_anchors_preset(Control.PRESET_TOP_LEFT)
		pc.position = Vector2(get_viewport().get_visible_rect().size.x * 0.5 - 220, -200)
		Sfx.play("achievement")
		var tw := create_tween()
		tw.tween_property(pc, "position:y", 20.0, 0.4).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(2.6)
		tw.tween_property(pc, "position:y", -220.0, 0.4)
		await tw.finished
		pc.queue_free()
	_toast_busy = false
