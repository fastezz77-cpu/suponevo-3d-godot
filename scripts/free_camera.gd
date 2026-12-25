extends Camera3D

@export var move_speed: float = 16.0
@export var sprint_multiplier: float = 3.2
@export var mouse_sensitivity: float = 0.0028
@export var world_env_path: NodePath = NodePath("../WorldEnvironment")
@export var sun_light_path: NodePath = NodePath("../SunLight")

var _yaw: float = 0.0
var _pitch: float = 0.0
var _rmb_looking: bool = false
var _locked_looking: bool = false
var _ui_blocking: bool = false
var _godray_mode: int = 0
var _quality_preset: int = 1 # 0=High, 1=Medium(Default Intel), 2=Fast
var _fps_limit_label: String = "Без лим."
var _fps_label: Label
var _fps_accum: float = 0.0

# --- Мобильное сенсорное управление (scripts/mobile_controls.gd) ---
var _touch_move: Vector2 = Vector2.ZERO   # x = стрейф (+вправо), y = вперёд (+)
var _touch_vertical: float = 0.0          # +1 вверх, -1 вниз
var _touch_sprint: bool = false
var _mobile_hud_active: bool = false
var _preset_cursor: int = 0
const PRESET_ORDER: Array[int] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]

const PRESETS := {
	KEY_1: {"name": "к.15 — ПОМАДОМА и Wildberries", "pos": Vector3(1.43, 2.4, 0.18), "look": Vector3(24.0, 2.0, -3.5)},
	KEY_2: {"name": "к.8 — Пятёрочка и К&Б", "pos": Vector3(135.0, 2.6, 56.0), "look": Vector3(122.0, 2.2, 34.0)},
	KEY_3: {"name": "3А (Супонево Life) — ВкусВилл и Свин Да Бык", "pos": Vector3(-72.0, 2.6, -24.0), "look": Vector3(-72.0, 2.4, -2.0)},
	KEY_4: {"name": "к.11 — Ермолино и ШефПорт", "pos": Vector3(236.0, 2.6, 38.0), "look": Vector3(212.0, 2.4, 24.0)},
	KEY_5: {"name": "Общий вид микрорайона Супонево", "pos": Vector3(-110.0, 72.0, 155.0), "look": Vector3(65.0, 8.0, 10.0)},
}

func _ready() -> void:
	set_fps_limit("unlimited")
	_build_fps_hud()
	_jump_to(KEY_1)

func set_fps_limit(mode: String) -> void:
	match mode:
		"unlimited":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0
			_fps_limit_label = "Без лим."
		"vsync":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
			Engine.max_fps = 0
			_fps_limit_label = "VSync"
		"60":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 60
			_fps_limit_label = "60 max"
		"90":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 90
			_fps_limit_label = "90 max"
		"120":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 120
			_fps_limit_label = "120 max"
		"144":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 144
			_fps_limit_label = "144 max"

func set_ui_blocking(blocked: bool) -> void:
	_ui_blocking = blocked
	if blocked:
		_rmb_looking = false
		_locked_looking = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

# ---------------- API для мобильного HUD ----------------
func set_touch_move(v: Vector2) -> void:
	_touch_move = v.limit_length(1.0)

func set_touch_vertical(v: float) -> void:
	_touch_vertical = clampf(v, -1.0, 1.0)

func set_touch_sprint(on: bool) -> void:
	_touch_sprint = on

func set_mobile_hud_active(active: bool) -> void:
	_mobile_hud_active = active
	if active:
		_rmb_looking = false
		_locked_looking = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		_touch_move = Vector2.ZERO
		_touch_vertical = 0.0

func apply_touch_look(delta_rad: Vector2) -> void:
	if _ui_blocking:
		return
	_yaw -= delta_rad.x
	_pitch = clampf(_pitch - delta_rad.y, -1.52, 1.52)
	rotation = Vector3(_pitch, _yaw, 0.0)

func next_view_preset() -> void:
	_preset_cursor = (_preset_cursor + 1) % PRESET_ORDER.size()
	_jump_to(PRESET_ORDER[_preset_cursor])

func cycle_quality_preset() -> void:
	_cycle_quality_preset()

func apply_quality_preset(preset: int) -> void:
	_quality_preset = ((preset % 3) + 3) % 3
	_apply_quality_preset()

func get_quality_preset() -> int:
	return _quality_preset
# ---------------------------------------------------------

func _build_fps_hud() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 11
	add_child(cl)
	_fps_label = Label.new()
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_label.add_theme_font_size_override("font_size", 15)
	_fps_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.85, 0.95))
	_fps_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_fps_label.add_theme_constant_override("shadow_offset_x", 1)
	_fps_label.add_theme_constant_override("shadow_offset_y", 1)
	_fps_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_fps_label.offset_left = -320
	_fps_label.offset_right = -14
	_fps_label.offset_top = 12
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cl.add_child(_fps_label)

func _jump_to(key: int) -> void:
	if not PRESETS.has(key):
		return
	var idx: int = PRESET_ORDER.find(key)
	if idx >= 0:
		_preset_cursor = idx
	var p: Dictionary = PRESETS[key]
	var pos: Vector3 = p["pos"]
	var look: Vector3 = p["look"]
	global_position = pos
	look_at(look, Vector3.UP)
	_yaw = rotation.y
	_pitch = rotation.x
	print("[Camera] %s" % str(p["name"]))

func _is_looking() -> bool:
	return _rmb_looking or _locked_looking

func _input(event: InputEvent) -> void:
	if _ui_blocking:
		return
	# Касания и эмулированные из них мышиные события обрабатывает мобильный HUD.
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION and (event is InputEventMouseButton or event is InputEventMouseMotion):
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if _mobile_hud_active and mb.button_index != MOUSE_BUTTON_WHEEL_UP and mb.button_index != MOUSE_BUTTON_WHEEL_DOWN:
			return
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_rmb_looking = mb.pressed
			if _rmb_looking:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			elif not _locked_looking:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			# Clicking 3D viewport toggles smooth mouse-look (Esc or J releases)
			_locked_looking = not _locked_looking
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if _locked_looking else Input.MOUSE_MODE_VISIBLE)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			move_speed = clampf(move_speed * 1.2, 2.0, 120.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			move_speed = clampf(move_speed / 1.2, 2.0, 120.0)
	elif event is InputEventMouseMotion and _is_looking():
		var mm := event as InputEventMouseMotion
		_yaw -= mm.relative.x * mouse_sensitivity
		_pitch = clampf(_pitch - mm.relative.y * mouse_sensitivity, -1.52, 1.52)
		rotation = Vector3(_pitch, _yaw, 0.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		var pk: int = ke.physical_keycode
		if pk == KEY_ESCAPE and _is_looking():
			_rmb_looking = false
			_locked_looking = false
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif PRESETS.has(pk):
			_jump_to(pk)
		elif pk == KEY_G:
			_cycle_godrays()
		elif pk == KEY_L:
			_rotate_sun()
		elif pk == KEY_O:
			_cycle_quality_preset()

func _process(delta: float) -> void:
	_fps_accum += delta
	if _fps_accum >= 0.25:
		_fps_accum = 0.0
		var fps: int = int(Engine.get_frames_per_second())
		var qnames: Array[String] = ["High", "Medium", "Fast"]
		var qname: String = qnames[_quality_preset]
		if _fps_label != null:
			_fps_label.text = "%d FPS  |  %s  |  %s (O)" % [fps, _fps_limit_label, qname]
		get_window().title = "Suponevo District V12 — %d FPS [%s, %s]" % [fps, _fps_limit_label, qname]

	var dir := Vector3.ZERO
	# Use physical keys so WASD works on both Russian and English keyboard layouts!
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir -= global_transform.basis.z
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir += global_transform.basis.z
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir -= global_transform.basis.x
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir += global_transform.basis.x
	if Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE):
		dir += Vector3.UP
	if Input.is_physical_key_pressed(KEY_Q) or Input.is_physical_key_pressed(KEY_CTRL):
		dir -= Vector3.UP

	# Сенсорный джойстик и кнопки ▲/▼ (работают и при открытом меню — нет, меню блокирует обзор, но движение допустимо)
	var flat_forward: Vector3 = -global_transform.basis.z
	var flat_right: Vector3 = global_transform.basis.x
	dir += flat_right * _touch_move.x + flat_forward * _touch_move.y
	dir += Vector3.UP * _touch_vertical

	if dir.length_squared() > 0.0001:
		var sprint: bool = Input.is_physical_key_pressed(KEY_SHIFT) or _touch_sprint
		var spd: float = move_speed * (sprint_multiplier if sprint else 1.0)
		var mag: float = minf(dir.length(), 1.0) if _touch_move.length_squared() > 0.0001 and dir.length() < 1.0 else 1.0
		global_position += dir.normalized() * mag * spd * delta

func _cycle_quality_preset() -> void:
	_quality_preset = (_quality_preset + 1) % 3
	_apply_quality_preset()

func _apply_quality_preset() -> void:
	var we := get_node_or_null(world_env_path) as WorldEnvironment
	var sun := get_node_or_null(sun_light_path) as DirectionalLight3D
	var vp := get_viewport()
	if we == null or we.environment == null:
		return
	var env := we.environment
	match _quality_preset:
		0: # High
			vp.scaling_3d_scale = 0.92
			env.sdfgi_enabled = true
			env.ssao_enabled = true
			env.volumetric_fog_enabled = true
			if sun: sun.directional_shadow_max_distance = 360.0
		1: # Medium (Optimized Intel GPU default)
			vp.scaling_3d_scale = 0.82
			env.sdfgi_enabled = true
			env.ssao_enabled = true
			env.volumetric_fog_enabled = true
			if sun: sun.directional_shadow_max_distance = 300.0
		2: # Fast (Max FPS on Intel GPU / mobile)
			vp.scaling_3d_scale = 0.72
			env.sdfgi_enabled = false
			env.ssao_enabled = false
			env.volumetric_fog_enabled = true
			if sun: sun.directional_shadow_max_distance = 220.0

func _cycle_godrays() -> void:
	var we := get_node_or_null(world_env_path) as WorldEnvironment
	var sun := get_node_or_null(sun_light_path) as DirectionalLight3D
	if we == null or we.environment == null:
		return
	_godray_mode = (_godray_mode + 1) % 4
	var env := we.environment
	match _godray_mode:
		0:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = 0.0036
			env.volumetric_fog_anisotropy = 0.84
			if sun: sun.light_volumetric_fog_energy = 5.5
		1:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = 0.0068
			env.volumetric_fog_anisotropy = 0.88
			if sun: sun.light_volumetric_fog_energy = 8.0
		2:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = 0.0018
			env.volumetric_fog_anisotropy = 0.74
			if sun: sun.light_volumetric_fog_energy = 2.8
		3:
			env.volumetric_fog_enabled = false

func _rotate_sun() -> void:
	var sun := get_node_or_null(sun_light_path) as DirectionalLight3D
	if sun != null:
		sun.rotate_y(deg_to_rad(20.0))
