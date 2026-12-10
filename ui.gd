class_name Ui
extends RefCounted

const PARCH = Color("f3e2b8")
const AMBER = Color("f0a830")
const ROT = Color("b3341f")
const SAP = Color("8fbf3a")
const DARK = Color("140c07")

static var _theme: Theme

static func _box(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 6
	return sb

static func make_theme() -> Theme:
	if _theme:
		return _theme
	var th := Theme.new()
	th.default_font_size = 28
	th.set_stylebox("normal", "Button", _box(Color("3a2414"), Color("c98a3a"), 3, 14))
	th.set_stylebox("hover", "Button", _box(Color("54331b"), AMBER, 3, 14))
	th.set_stylebox("pressed", "Button", _box(Color("22140a"), SAP, 3, 14))
	th.set_stylebox("disabled", "Button", _box(Color(0.12, 0.09, 0.07, 0.8), Color(0.3, 0.25, 0.2), 2, 14))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", PARCH)
	th.set_color("font_hover_color", "Button", Color.WHITE)
	th.set_color("font_pressed_color", "Button", SAP)
	th.set_color("font_disabled_color", "Button", Color(0.45, 0.4, 0.33))
	th.set_font_size("font_size", "Button", 30)
	var panel := _box(Color(0.07, 0.04, 0.025, 0.9), Color("c98a3a"), 2, 18)
	th.set_stylebox("panel", "PanelContainer", panel)
	th.set_stylebox("panel", "Panel", panel)
	th.set_color("font_color", "Label", PARCH)
	th.set_constant("separation", "VBoxContainer", 12)
	th.set_constant("separation", "HBoxContainer", 14)
	_theme = th
	return th

static func btn(text: String, cb: Callable = Callable(), min_size: Vector2 = Vector2(280, 92)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	if cb.is_valid():
		b.pressed.connect(func():
			Sfx.play("click")
			cb.call())
	return b

static func lbl(text: String, size: int = 28, color: Color = PARCH, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align as HorizontalAlignment
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func root_control(parent: Node) -> Control:
	var layer := CanvasLayer.new()
	parent.add_child(layer)
	var c := Control.new()
	c.theme = make_theme()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(c)
	return c

static func panel(parent: Control, anchor: int = Control.PRESET_CENTER, size: Vector2 = Vector2(700, 400)) -> VBoxContainer:
	var pc := PanelContainer.new()
	parent.add_child(pc)
	pc.custom_minimum_size = size
	pc.set_anchors_and_offsets_preset(anchor, Control.PRESET_MODE_MINSIZE, 0)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	return vb
