extends CanvasLayer
## Мобильное сенсорное управление (Suponevo District V12).
## Слева внизу — виртуальный джойстик (привязан к event.index касания),
## правая половина — свайп-обзор, справа внизу — кнопки ▲ ▼ ⚡ ☀ 📍 ⚙.
## Автопоказ на сенсорных устройствах; клавиша M или меню J — вкл/выкл HUD.

@export var camera_path: NodePath = NodePath("../FreeCamera")
@export var weather_path: NodePath = NodePath("../WeatherSystem")
@export var look_sensitivity: float = 0.0042
@export var joystick_radius: float = 78.0
@export var joystick_margin: float = 36.0
@export var force_show_on_desktop: bool = false

const MOUSE_INDEX: int = -2

var hud_visible: bool = false
var is_mobile_device: bool = false

var _camera: Node = null
var _weather: Node = null

var _joy_index: int = -1
var _joy_center: Vector2 = Vector2.ZERO
var _joy_knob: Vector2 = Vector2.ZERO
var _look_index: int = -1
var _mouse_joy: bool = false
var _mouse_look: bool = false

var _up_held: bool = false
var _down_held: bool = false
var _sprint_on: bool = false

var _root: Control
var _joy_draw: Control
var _buttons: Array[Button] = []
var _btn_up: Button
var _btn_down: Button
var _btn_sprint: Button
var _btn_weather: Button
var _btn_preset: Button
var _btn_quality: Button
var _toggle_btn: Button

func _ready() -> void:
	layer = 9
	_camera = get_node_or_null(camera_path)
	_weather = get_node_or_null(weather_path)
	is_mobile_device = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	_build_ui()
	get_viewport().size_changed.connect(_layout)
	set_hud_visible(is_mobile_device or force_show_on_desktop)
	if is_mobile_device and _camera != null and _camera.has_method("apply_quality_preset"):
		# На телефоне/планшете сразу лёгкий пресет Fast + мягкий render scale.
		_camera.call("apply_quality_preset", 2)
		var vp: Viewport = get_viewport()
		vp.scaling_3d_scale = minf(vp.scaling_3d_scale, 0.6)
	print("[MobileControls] touch=%s hud=%s" % [str(is_mobile_device), str(hud_visible)])

func is_hud_visible() -> bool:
	return hud_visible

func set_hud_visible(v: bool) -> void:
	hud_visible = v
	_root.visible = v
	_reset_touches()
	if _camera != null and _camera.has_method("set_mobile_hud_active"):
		_camera.call("set_mobile_hud_active", v)
	_refresh_toggle_text()

func toggle_hud() -> void:
	set_hud_visible(not hud_visible)

func _refresh_toggle_text() -> void:
	if _toggle_btn != null:
		_toggle_btn.text = "Сенсорное управление: ВКЛ" if hud_visible else "Сенсорное управление: ВЫКЛ"

# ---------------------------------------------------------------- UI
func _make_round_style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	return sb

func _make_button(txt: String, font_px: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.add_theme_font_size_override("font_size", font_px)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	b.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.7, 1))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1, 1))
	b.add_theme_stylebox_override("normal", _make_round_style(Color(0.08, 0.10, 0.15, 0.48), Color(1, 1, 1, 0.35), 18))
	b.add_theme_stylebox_override("hover", _make_round_style(Color(0.12, 0.15, 0.22, 0.58), Color(1, 1, 1, 0.45), 18))
	b.add_theme_stylebox_override("pressed", _make_round_style(Color(0.95, 0.75, 0.25, 0.62), Color(1, 0.9, 0.5, 0.8), 18))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_root.add_child(b)
	_buttons.append(b)
	return b

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "MobileHUD"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_joy_draw = Control.new()
	_joy_draw.name = "JoystickDraw"
	_joy_draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	_joy_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_draw.draw.connect(_draw_joystick)
	_root.add_child(_joy_draw)

	_btn_up = _make_button("▲", 30)
	_btn_down = _make_button("▼", 30)
	_btn_sprint = _make_button("⚡", 28)
	_btn_weather = _make_button("☀", 28)
	_btn_preset = _make_button("📍", 26)
	_btn_quality = _make_button("⚙", 28)
	_btn_sprint.toggle_mode = true

	_btn_up.button_down.connect(func() -> void: _set_vertical(true, true))
	_btn_up.button_up.connect(func() -> void: _set_vertical(true, false))
	_btn_down.button_down.connect(func() -> void: _set_vertical(false, true))
	_btn_down.button_up.connect(func() -> void: _set_vertical(false, false))
	_btn_sprint.toggled.connect(_on_sprint_toggled)
	_btn_weather.pressed.connect(_on_weather_pressed)
	_btn_preset.pressed.connect(_on_preset_pressed)
	_btn_quality.pressed.connect(_on_quality_pressed)

	# Маленькая кнопка вкл/выкл сенсорного HUD (видна всегда, удобно на ПК для теста).
	_toggle_btn = Button.new()
	_toggle_btn.name = "MobileToggle"
	_toggle_btn.focus_mode = Control.FOCUS_NONE
	_toggle_btn.add_theme_font_size_override("font_size", 12)
	_toggle_btn.modulate = Color(1, 1, 1, 0.8)
	_toggle_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toggle_btn.offset_left = -250
	_toggle_btn.offset_right = -14
	_toggle_btn.offset_top = 38
	_toggle_btn.offset_bottom = 66
	_toggle_btn.pressed.connect(toggle_hud)
	add_child(_toggle_btn)
	_refresh_toggle_text()
	_layout()

func _layout() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var bs: float = clampf(minf(vs.x, vs.y) * 0.13, 58.0, 92.0)
	var gap: float = 12.0
	var m: float = 22.0
	# Правая колонка: ▲ сверху, ▼ под ней у правого края
	_place(_btn_up, Vector2(vs.x - m - bs, vs.y - m - bs * 2.0 - gap), bs)
	_place(_btn_down, Vector2(vs.x - m - bs, vs.y - m - bs), bs)
	# Левее — сетка 2x2: ⚡ ☀ / 📍 ⚙
	var col2_x: float = vs.x - m - bs * 2.0 - gap * 2.0
	var col1_x: float = col2_x - bs - gap
	_place(_btn_sprint, Vector2(col1_x, vs.y - m - bs * 2.0 - gap), bs)
	_place(_btn_weather, Vector2(col2_x, vs.y - m - bs * 2.0 - gap), bs)
	_place(_btn_preset, Vector2(col1_x, vs.y - m - bs), bs)
	_place(_btn_quality, Vector2(col2_x, vs.y - m - bs), bs)

	joystick_radius = clampf(minf(vs.x, vs.y) * 0.16, 62.0, 110.0)
	if _joy_index == -1 and not _mouse_joy:
		_joy_center = _default_joy_center()
		_joy_knob = _joy_center
	_joy_draw.queue_redraw()

func _place(b: Button, pos: Vector2, s: float) -> void:
	b.position = pos
	b.size = Vector2(s, s)
	b.custom_minimum_size = Vector2(s, s)

func _default_joy_center() -> Vector2:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	return Vector2(joystick_margin + joystick_radius, vs.y - joystick_margin - joystick_radius)

func _draw_joystick() -> void:
	var c: Vector2 = _joy_center
	var r: float = joystick_radius
	_joy_draw.draw_circle(c, r, Color(0.08, 0.10, 0.15, 0.38))
	_joy_draw.draw_arc(c, r, 0.0, TAU, 64, Color(1, 1, 1, 0.45), 3.0, true)
	_joy_draw.draw_arc(c, r * 0.55, 0.0, TAU, 48, Color(1, 1, 1, 0.18), 2.0, true)
	var active: bool = _joy_index != -1 or _mouse_joy
	var knob_col: Color = Color(0.95, 0.78, 0.30, 0.75) if active else Color(0.9, 0.92, 1.0, 0.55)
	_joy_draw.draw_circle(_joy_knob, r * 0.42, knob_col)
	_joy_draw.draw_arc(_joy_knob, r * 0.42, 0.0, TAU, 40, Color(1, 1, 1, 0.6), 2.0, true)

# ---------------------------------------------------------------- actions
func _set_vertical(is_up: bool, pressed: bool) -> void:
	if is_up:
		_up_held = pressed
	else:
		_down_held = pressed
	_push_vertical()

func _push_vertical() -> void:
	if _camera != null and _camera.has_method("set_touch_vertical"):
		var v: float = (1.0 if _up_held else 0.0) - (1.0 if _down_held else 0.0)
		_camera.call("set_touch_vertical", v)

func _on_sprint_toggled(on: bool) -> void:
	_sprint_on = on
	if _camera != null and _camera.has_method("set_touch_sprint"):
		_camera.call("set_touch_sprint", on)

func _on_weather_pressed() -> void:
	if _weather != null and _weather.has_method("toggle_panel"):
		_weather.call("toggle_panel")

func _on_preset_pressed() -> void:
	if _camera != null and _camera.has_method("next_view_preset"):
		_camera.call("next_view_preset")

func _on_quality_pressed() -> void:
	if _camera != null and _camera.has_method("cycle_quality_preset"):
		_camera.call("cycle_quality_preset")

func _send_move(v: Vector2) -> void:
	if _camera != null and _camera.has_method("set_touch_move"):
		_camera.call("set_touch_move", v)

func _send_look(rel: Vector2) -> void:
	if _camera != null and _camera.has_method("apply_touch_look"):
		_camera.call("apply_touch_look", rel * look_sensitivity)

# ---------------------------------------------------------------- touch logic
func _panel_blocks(pos: Vector2) -> bool:
	if _weather != null and _weather.has_method("is_point_over_panel"):
		var blocked: bool = _weather.call("is_point_over_panel", pos)
		return blocked
	return false

func _over_button(pos: Vector2) -> bool:
	for b in _buttons:
		if b.visible and b.get_global_rect().has_point(pos):
			return true
	return false

func _in_joystick_zone(pos: Vector2) -> bool:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	return pos.x < vs.x * 0.42 and pos.y > vs.y * 0.38

func _joy_begin(pos: Vector2) -> void:
	# Плавающая база: центр появляется там, где палец коснулся левой нижней зоны.
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var r: float = joystick_radius
	_joy_center = Vector2(clampf(pos.x, r * 0.6, vs.x * 0.42), clampf(pos.y, r * 0.6, vs.y - r * 0.6))
	_joy_knob = _joy_center
	_joy_update(pos)

func _joy_update(pos: Vector2) -> void:
	var off: Vector2 = pos - _joy_center
	var r: float = joystick_radius
	if off.length() > r:
		off = off.normalized() * r
	_joy_knob = _joy_center + off
	var v: Vector2 = off / r
	if v.length() < 0.12:
		v = Vector2.ZERO
	# Экранный Y вниз => вперёд = -Y
	_send_move(Vector2(v.x, -v.y))
	_joy_draw.queue_redraw()

func _joy_end() -> void:
	_joy_index = -1
	_mouse_joy = false
	_joy_center = _default_joy_center()
	_joy_knob = _joy_center
	_send_move(Vector2.ZERO)
	_joy_draw.queue_redraw()

func _reset_touches() -> void:
	_look_index = -1
	_mouse_look = false
	_joy_end()
	_up_held = false
	_down_held = false
	_push_vertical()

func _press(pos: Vector2, index: int) -> void:
	if _panel_blocks(pos) or _over_button(pos):
		return
	if _joy_index == -1 and not _mouse_joy and _in_joystick_zone(pos):
		if index == MOUSE_INDEX:
			_mouse_joy = true
		else:
			_joy_index = index
		_joy_begin(pos)
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if pos.x >= vs.x * 0.42 and _look_index == -1 and not _mouse_look:
		if index == MOUSE_INDEX:
			_mouse_look = true
		else:
			_look_index = index

func _release(index: int) -> void:
	if index == _joy_index or (index == MOUSE_INDEX and _mouse_joy):
		_joy_end()
	if index == _look_index:
		_look_index = -1
	if index == MOUSE_INDEX and _mouse_look:
		_mouse_look = false

func _drag(index: int, pos: Vector2, rel: Vector2) -> void:
	if index == _joy_index or (index == MOUSE_INDEX and _mouse_joy):
		_joy_update(pos)
	elif index == _look_index or (index == MOUSE_INDEX and _mouse_look):
		_send_look(rel)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and ke.physical_keycode == KEY_M:
			toggle_hud()
			get_viewport().set_input_as_handled()
		return
	if not hud_visible:
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_press(st.position, st.index)
		else:
			_release(st.index)
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_drag(sd.index, sd.position, sd.relative)
	elif event is InputEventMouseButton:
		# Тест мышью на ПК (эмулированные из касаний события пропускаем).
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION or mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press(mb.position, MOUSE_INDEX)
		else:
			_release(MOUSE_INDEX)
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if _mouse_joy or _mouse_look:
			_drag(MOUSE_INDEX, mm.position, mm.relative)
