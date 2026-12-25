extends Camera3D

@export var move_speed: float = 16.0
@export var sprint_multiplier: float = 3.2
@export var mouse_sensitivity: float = 0.0028
@export var world_env_path: NodePath = NodePath("../WorldEnvironment")
@export var sun_light_path: NodePath = NodePath("../SunLight")

var external_control: bool = true

var _yaw: float = 0.0
var _pitch: float = 0.0
var _ui_blocking: bool = false
var _godray_mode: int = 0
var _quality_preset: int = 1 # 0=High, 1=Medium, 2=Fast
var _upscale_preset: int = 1 # 0=FSR2 Quality (75%), 1=FSR2 Balanced (67%), 2=FSR2 Max FPS (58%), 3=Native (100%)
var _fps_limit_label: String = "Без лим."
var _fps_limit_mode: String = "unlimited"

var _touch_move: Vector2 = Vector2.ZERO
var _touch_vertical: float = 0.0
var _touch_sprint: bool = false
var _mobile_hud_active: bool = false
var _preset_cursor: int = 0
const PRESET_ORDER: Array[int] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]

const PRESETS: Dictionary = {
	KEY_1: {"name": "к.15 — ПОМАДОМА и Wildberries", "pos": Vector3(1.43, 2.4, 0.18), "look": Vector3(24.0, 2.0, -3.5)},
	KEY_2: {"name": "к.8 — Пятёрочка и К&Б", "pos": Vector3(135.0, 2.6, 56.0), "look": Vector3(122.0, 2.2, 34.0)},
	KEY_3: {"name": "3А (Супонево Life) — ВкусВилл и Свин Да Бык", "pos": Vector3(-72.0, 2.6, -24.0), "look": Vector3(-72.0, 2.4, -2.0)},
	KEY_4: {"name": "к.11 — Ермолино и ШефПорт", "pos": Vector3(236.0, 2.6, 38.0), "look": Vector3(212.0, 2.4, 24.0)},
	KEY_5: {"name": "Общий вид микрорайона Супонево", "pos": Vector3(-110.0, 72.0, 155.0), "look": Vector3(65.0, 8.0, 10.0)},
}

const UPSCALE_NAMES: Array[String] = [
	"Масштаб 78% (Качество)",
	"Масштаб 70% (Баланс)",
	"Масштаб 60% (Макс FPS)",
	"Нативное (100%)",
]

func _ready() -> void:
	set_fps_limit("unlimited")
	_apply_upscale_preset()
	_apply_quality_preset()

func set_fps_limit(mode: String) -> void:
	_fps_limit_mode = mode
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

func get_fps_limit_label() -> String:
	return _fps_limit_label

func get_fps_limit_mode() -> String:
	return _fps_limit_mode

func set_quality_preset(idx: int) -> void:
	_quality_preset = clampi(idx, 0, 2)
	_apply_quality_preset()

func get_quality_preset() -> int:
	return _quality_preset

func get_quality_name() -> String:
	var names: Array[String] = ["Высокая", "Средняя", "Быстрая"]
	return names[_quality_preset]

func set_upscale_preset(idx: int) -> void:
	_upscale_preset = clampi(idx, 0, 3)
	_apply_upscale_preset()

func get_upscale_preset() -> int:
	return _upscale_preset

func get_upscale_name() -> String:
	return UPSCALE_NAMES[_upscale_preset]

func set_ui_blocking(blocked: bool) -> void:
	_ui_blocking = blocked
	if blocked:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func set_touch_move(v: Vector2) -> void:
	_touch_move = v.limit_length(1.0)

func set_touch_vertical(v: float) -> void:
	_touch_vertical = clampf(v, -1.0, 1.0)

func set_touch_sprint(on: bool) -> void:
	_touch_sprint = on

func set_mobile_hud_active(active: bool) -> void:
	_mobile_hud_active = active

func add_touch_look(delta_px: Vector2) -> void:
	var gw: Node = get_node_or_null("../GameWorld")
	if gw != null and gw.has_method("add_look_delta"):
		gw.call("add_look_delta", delta_px)
		return
	_yaw -= delta_px.x * mouse_sensitivity * 1.15
	_pitch = clampf(_pitch - delta_px.y * mouse_sensitivity * 1.15, -1.48, 1.48)
	rotation = Vector3(_pitch, _yaw, 0.0)

func cycle_preset() -> void:
	_preset_cursor = (_preset_cursor + 1) % PRESET_ORDER.size()
	var gw: Node = get_node_or_null("../GameWorld")
	if gw != null and gw.has_method("teleport_to_preset_index"):
		gw.call("teleport_to_preset_index", _preset_cursor)

func cycle_quality_preset() -> void:
	_quality_preset = (_quality_preset + 1) % 3
	_apply_quality_preset()

func _apply_upscale_preset() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.use_taa = false
	match _upscale_preset:
		0:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 0.78
			vp.fsr_sharpness = 0.2
		1:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 0.70
			vp.fsr_sharpness = 0.2
		2:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 0.60
			vp.fsr_sharpness = 0.2
		3:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 1.0
	print("[Graphics] Upscaling=%s | mode=%d | scale=%.2f | msaa=%d" % [
		UPSCALE_NAMES[_upscale_preset], int(vp.scaling_3d_mode), vp.scaling_3d_scale, int(vp.msaa_3d)
	])

func _apply_quality_preset() -> void:
	var we: WorldEnvironment = get_node_or_null(world_env_path) as WorldEnvironment
	var sun: DirectionalLight3D = get_node_or_null(sun_light_path) as DirectionalLight3D
	if we == null or we.environment == null:
		return
	var env: Environment = we.environment
	# Always keep heavy raymarched/GI passes disabled for 100 FPS on Intel Iris Xe
	env.sdfgi_enabled = false
	env.ssil_enabled = false
	env.ssr_enabled = false
	env.volumetric_fog_enabled = false
	if sun != null:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_blend_splits = false
		sun.directional_shadow_split_1 = 0.16
	match _quality_preset:
		0:
			env.ssao_enabled = true
			env.glow_enabled = true
			if sun != null:
				sun.directional_shadow_max_distance = 140.0
		1:
			env.ssao_enabled = false
			env.glow_enabled = true
			if sun != null:
				sun.directional_shadow_max_distance = 100.0
		2:
			env.ssao_enabled = false
			env.glow_enabled = false
			if sun != null:
				sun.directional_shadow_max_distance = 85.0
