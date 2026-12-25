extends Node3D

@export var camera_path: NodePath = NodePath("../FreeCamera")
@export var district_path: NodePath = NodePath("../SuponevoDistrict")
@export var weather_path: NodePath = NodePath("../WeatherSystem")
@export var sun_light_path: NodePath = NodePath("../SunLight")
@export var world_env_path: NodePath = NodePath("../WorldEnvironment")

const PLAYER_GLB_PATH: String = "res://models/future_character.glb"
const CAR_GLB_PATH: String = "res://models/hypercar.glb"

const LOOP_ANIMS: Array[String] = [
	"Idle_Breathe", "Walk", "Run", "Sprint_Jet",
	"Crouch_Idle", "Crouch_Walk", "Jetpack_Hover",
	"Drive_Car", "Sit_Chair", "Sit_Ground"
]
const EMOTE_ANIMS: Array[String] = [
	"Wave_Greeting", "Check_HoloWrist", "Sit_Chair", "Victory_Pose", "Dodge_Side"
]

const SHOP_BAY_NAMES: Dictionary = {
	"V10_Bay_3А (Супонево Life)_39": "Пятёрочка (3А)",
	"V10_Bay_3А_(Супонево_Life)_39": "Пятёрочка (3А)",
	"V10_Bay_3А (Супонево Life)_40": "Свин Да Бык (3А)",
	"V10_Bay_3А_(Супонево_Life)_40": "Свин Да Бык (3А)",
	"V10_Bay_3А (Супонево Life)_41": "Красное&Белое (3А)",
	"V10_Bay_3А_(Супонево_Life)_41": "Красное&Белое (3А)",
	"V10_Bay_3А (Супонево Life)_42": "Планета Здоровья (3А)",
	"V10_Bay_3А_(Супонево_Life)_42": "Планета Здоровья (3А)",
	"V10_Bay_3А (Супонево Life)_43": "ВкусВилл (3А)",
	"V10_Bay_3А_(Супонево_Life)_43": "ВкусВилл (3А)",
	"V10_Bay_3А (Супонево Life)_44": "Wildberries (3А)",
	"V10_Bay_3А_(Супонево_Life)_44": "Wildberries (3А)",
	"V10_Bay_к.1_1": "Здесь был Чехов (к.1)",
	"V10_Bay_к.1_2": "Ваша пицца (к.1)",
	"V10_Bay_к.1_3": "Хмель&Солод (к.1)",
	"V10_Bay_к.1_4": "Аптека Здоровье (к.1)",
	"V10_Bay_к.1_5": "MiX (к.1)",
	"V10_Bay_к.1_6": "Яндекс Маркет (к.1)",
	"V10_Bay_к.2_7": "Улыбка радуги (к.2)",
	"V10_Bay_к.2_8": "Kerama Marazzi (к.2)",
	"V10_Bay_к.2_9": "Ozon (к.2)",
	"V10_Bay_к.2_10": "МАГНАТ (к.2)",
	"V10_Bay_к.3_27": "Мои Документы (к.3)",
	"V10_Bay_к.3_28": "Мила Дент (к.3)",
	"V10_Bay_к.4_16": "First hand (к.4)",
	"V10_Bay_к.4_17": "Салон красоты (к.4)",
	"V10_Bay_к.5_21": "ПОМАДОМА (к.5)",
	"V10_Bay_к.5_22": "Ozon (к.5)",
	"V10_Bay_к.5_23": "Wildberries (к.5)",
	"V10_Bay_к.5_24": "ОдинМед (к.5)",
	"V10_Bay_к.5_25": "ЭКОПродукты (к.5)",
	"V10_Bay_к.5_26": "Пицца Паоло (к.5)",
	"V10_Bay_к.6_61": "Дикси (к.6)",
	"V10_Bay_к.6_62": "Горздрав (к.6)",
	"V10_Bay_к.7_29": "Чижик (к.7)",
	"V10_Bay_к.7_30": "Аптека Апрель (к.7)",
	"V10_Bay_к.7_31": "Планета Здоровья (к.7)",
	"V10_Bay_к.7_32": "Ортека (к.7)",
	"V10_Bay_к.7_33": "Ozon (к.7)",
	"V10_Bay_к.8_34": "Пятёрочка (к.8)",
	"V10_Bay_к.8_35": "Красное&Белое (к.8)",
	"V10_Bay_к.8_36": "Буханка (к.8)",
	"V10_Bay_к.8_37": "Ozon (к.8)",
	"V10_Bay_к.8_38": "Wildberries (к.8)",
	"V10_Bay_к.9_18": "Бирфест (к.9)",
	"V10_Bay_к.9_19": "Арт Рум (к.9)",
	"V10_Bay_к.9_20": "Салон красоты (к.9)",
	"V10_Bay_к.10_11": "Wildberries (к.10)",
	"V10_Bay_к.10_12": "Авокадо (к.10)",
	"V10_Bay_к.10_13": "Яндекс Маркет (к.10)",
	"V10_Bay_к.10_14": "Ozon (к.10)",
	"V10_Bay_к.10_15": "Фермерское мясо (к.10)",
	"V10_Bay_к.11_45": "Мультик (к.11)",
	"V10_Bay_к.11_46": "Пекарня (к.11)",
	"V10_Bay_к.11_47": "Мясной (к.11)",
	"V10_Bay_к.11_48": "ШефПорт (к.11)",
	"V10_Bay_к.11_49": "Папа Крафт (к.11)",
	"V10_Bay_к.11_50": "Ермолино (к.11)",
	"V10_Bay_к.11_51": "Ozon (к.11)",
	"V10_Bay_к.14_58": "Буханка (к.14)",
	"V10_Bay_к.14_59": "Наследие (к.14)",
	"V10_Bay_к.14_60": "Ozon (к.14)",
	"V10_Bay_к.15_52": "ПОМАДОМА (к.15)",
	"V10_Bay_к.15_53": "Красное&Белое (к.15)",
	"V10_Bay_к.15_54": "Винлаб (к.15)",
	"V10_Bay_к.15_55": "Строитель (к.15)",
	"V10_Bay_к.15_56": "STKtechnika.ru (к.15)",
	"V10_Bay_к.15_57": "Wildberries (к.15)",
}

# --- App & Gameplay State ---
var _app_state: String = "menu" # "menu", "playing", "paused"
var _control_mode: String = "player" # "player", "car", "freecam"
var _mouse_sens: float = 0.0026

# --- Scene References ---
var _cam: Camera3D
var _sun: DirectionalLight3D
var _env: Environment
var _weather: Node
var _district: Node3D

# --- Player (EXO-09 Vanguard) ---
var _player_root: Node3D
var _player_model: Node3D
var _anim_player: AnimationPlayer
var _anim_names: Array[String] = []
var _cur_anim: String = ""
var _player_vel: Vector3 = Vector3.ZERO
var _player_yaw: float = 0.0
var _player_on_ground: bool = true
var _player_crouch: bool = false
var _jetpack_on: bool = false
var _jetpack_cones: Array[MeshInstance3D] = []
var _jetpack_light: OmniLight3D
var _action_state: String = "normal" # "normal", "opening_door", "entering_car", "in_car", "exiting_car", "emote"
var _action_timer: float = 0.0
var _emote_idx: int = 0

# --- Camera Orbit / FreeCam / Menu ---
var _cam_yaw: float = 0.0
var _cam_pitch: float = -0.22
var _cam_dist: float = 4.6
var _freecam_pos: Vector3 = Vector3(1.43, 3.0, 4.5)
var _menu_angle: float = 0.0
var _saved_sun_rot: Vector3 = Vector3.ZERO
var _saved_sun_color: Color = Color(1.0, 0.94, 0.84, 1.0)
var _saved_sun_energy: float = 1.45

# --- Hypercar (Vanguard GT-X) ---
var _car_root: Node3D
var _car_model: Node3D
var _car_body: Node3D
var _car_door_fl: Node3D
var _wheel_fl: Node3D
var _wheel_fr: Node3D
var _wheel_rl: Node3D
var _wheel_rr: Node3D
var _car_speed: float = 0.0
var _car_steer: float = 0.0
var _car_wheel_spin: float = 0.0
var _car_door_angle: float = 0.0
var _car_door_target: float = 0.0
var _car_roll: float = 0.0
var _car_pitch: float = 0.0
var _car_lights_on: bool = true
var _car_braking: bool = false
var _car_drifting: bool = false
var _car_headlight_nodes: Array[Node3D] = []
var _car_underglow_light: OmniLight3D
var _mat_headlight: BaseMaterial3D
var _mat_taillight: BaseMaterial3D
var _mat_underglow: BaseMaterial3D
var _mat_intake: BaseMaterial3D

# --- Interactive Shop Doors ---
var _doors: Array[Dictionary] = []
var _doors_built: bool = false
var _nearest_door_idx: int = -1
var _door_scan_accum: float = 0.0
var _last_prompt_text: String = ""
var _last_controls_text: String = ""
var _last_speed_kmh: int = -1
var _last_speed_meta: String = ""

# --- UI Nodes ---
var _ui_layer: CanvasLayer
var _fps_label: Label
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _speed_panel: PanelContainer
var _speed_val_label: Label
var _speed_meta_label: Label
var _controls_label: Label

var _menu_root: Control
var _menu_main_box: PanelContainer
var _menu_settings_box: PanelContainer

var _pause_root: Control
var _pause_main_box: PanelContainer
var _pause_settings_box: PanelContainer
var _pause_tp_box: PanelContainer

var _sens_sliders: Array[HSlider] = []
var _sens_labels: Array[Label] = []
var _qual_buttons: Array[Button] = []
var _upscale_buttons: Array[Button] = []
var _fps_buttons: Array[Button] = []

# --- Honest FPS measurement ---
var _fps_frame_times: Array[int] = []
var _fps_update_accum: float = 0.0
var _honest_fps: float = 0.0

func _ready() -> void:
	_cam = get_node_or_null(camera_path) as Camera3D
	_district = get_node_or_null(district_path) as Node3D
	_weather = get_node_or_null(weather_path)
	_sun = get_node_or_null(sun_light_path) as DirectionalLight3D
	var we: WorldEnvironment = get_node_or_null(world_env_path) as WorldEnvironment
	if we != null:
		_env = we.environment
	if _sun != null:
		_saved_sun_rot = _sun.rotation
		_saved_sun_color = _sun.light_color
		_saved_sun_energy = _sun.light_energy

	_spawn_player()
	_spawn_hypercar()
	_build_ui()

	if _district != null:
		if _district.has_signal("cycles_ready"):
			_district.connect("cycles_ready", Callable(self, "_on_district_ready"))
		call_deferred("_try_build_doors_from_district")

	_enter_main_menu()

# ============================================================================
# Bulletproof GLB Loader (PackedScene first, GLTFDocument fallback if unimported)
# ============================================================================
func load_glb_scene(res_path: String) -> Node3D:
	if ResourceLoader.exists(res_path):
		var res: Resource = load(res_path)
		if res is PackedScene:
			var inst: Node = (res as PackedScene).instantiate()
			if inst is Node3D:
				return inst as Node3D
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	var gltf_doc: GLTFDocument = GLTFDocument.new()
	var gltf_state: GLTFState = GLTFState.new()
	var err: Error = gltf_doc.append_from_file(abs_path, gltf_state)
	if err != OK:
		push_error("[GameWorld] Failed to load GLB '%s' via GLTFDocument (err=%d)" % [res_path, int(err)])
		return null
	var gen: Node = gltf_doc.generate_scene(gltf_state)
	if gen is Node3D:
		return gen as Node3D
	return null

# ============================================================================
# Player: EXO-09 Vanguard
# ============================================================================
func _spawn_player() -> void:
	_player_root = Node3D.new()
	_player_root.name = "EXO09_Player"
	_player_root.position = Vector3(1.4, 0.0, 2.0)
	add_child(_player_root)

	_player_model = load_glb_scene(PLAYER_GLB_PATH)
	if _player_model == null:
		push_error("[EXO-09 Vanguard] Model failed to load!")
		return
	_player_root.add_child(_player_model)

	var mesh_count: int = _count_meshes(_player_model)
	_anim_player = _find_animation_player(_player_model)
	_anim_names.clear()
	if _anim_player != null:
		var raw_list: PackedStringArray = _anim_player.get_animation_list()
		for aname: String in raw_list:
			_anim_names.append(aname)
			var anim: Animation = _anim_player.get_animation(aname)
			if anim != null:
				if _is_loop_anim(aname):
					anim.loop_mode = Animation.LOOP_LINEAR
				else:
					anim.loop_mode = Animation.LOOP_NONE
		_play_anim("Idle_Breathe", true)

	_build_jetpack_vfx()
	print("[EXO-09 Vanguard] Loaded: %d meshes | %d animations: %s" % [mesh_count, _anim_names.size(), ", ".join(_anim_names)])

func _is_loop_anim(aname: String) -> bool:
	for la: String in LOOP_ANIMS:
		if aname == la or aname.ends_with("/" + la):
			return true
	return false

func _resolve_anim_name(short_name: String) -> String:
	if _anim_player == null:
		return ""
	if _anim_player.has_animation(short_name):
		return short_name
	for aname: String in _anim_names:
		if aname.ends_with("/" + short_name) or aname.to_lower() == short_name.to_lower():
			return aname
	return ""

func _play_anim(short_name: String, force: bool = false) -> void:
	if _anim_player == null:
		return
	var full: String = _resolve_anim_name(short_name)
	if full.is_empty():
		return
	if not force and _cur_anim == full and _anim_player.is_playing():
		return
	_cur_anim = full
	_anim_player.play(full, 0.18)

func _build_jetpack_vfx() -> void:
	_jetpack_cones.clear()
	var cone_mesh: CylinderMesh = CylinderMesh.new()
	cone_mesh.top_radius = 0.035
	cone_mesh.bottom_radius = 0.14
	cone_mesh.height = 0.95
	cone_mesh.radial_segments = 12

	var cone_mat: StandardMaterial3D = StandardMaterial3D.new()
	cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cone_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	cone_mat.albedo_color = Color(0.22, 0.88, 1.0, 0.82)
	cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var offsets: Array[Vector3] = [Vector3(-0.14, 0.92, -0.22), Vector3(0.14, 0.92, -0.22)]
	for off: Vector3 in offsets:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = cone_mesh
		mi.material_override = cone_mat
		mi.position = off
		mi.visible = false
		_player_model.add_child(mi)
		_jetpack_cones.append(mi)

	_jetpack_light = OmniLight3D.new()
	_jetpack_light.light_color = Color(0.18, 0.86, 1.0)
	_jetpack_light.light_energy = 4.5
	_jetpack_light.omni_range = 6.5
	_jetpack_light.shadow_enabled = false
	_jetpack_light.position = Vector3(0.0, 1.05, -0.28)
	_jetpack_light.visible = false
	_player_model.add_child(_jetpack_light)

# ============================================================================
# Hypercar: Vanguard GT-X
# ============================================================================
func _spawn_hypercar() -> void:
	_car_root = Node3D.new()
	_car_root.name = "Vanguard_GTX"
	_car_root.position = Vector3(-1.6, 0.0, 4.8)
	_car_root.rotation.y = atan2(-0.28, -0.96)
	add_child(_car_root)

	_car_model = load_glb_scene(CAR_GLB_PATH)
	if _car_model == null:
		push_error("[Vanguard GT-X] Model failed to load!")
		return
	_car_root.add_child(_car_model)

	_car_body = _find_node_by_name(_car_model, "Car_Body")
	if _car_body == null:
		_car_body = _car_model
	_car_door_fl = _find_node_by_name(_car_model, "Door_FL")
	_wheel_fl = _find_node_by_name(_car_model, "Wheel_FL")
	_wheel_fr = _find_node_by_name(_car_model, "Wheel_FR")
	_wheel_rl = _find_node_by_name(_car_model, "Wheel_RL")
	_wheel_rr = _find_node_by_name(_car_model, "Wheel_RR")

	_enhance_car_materials(_car_model)
	_build_car_lights()

	var mesh_count: int = _count_meshes(_car_model)
	var wheels_found: int = 0
	if _wheel_fl != null:
		wheels_found += 1
	if _wheel_fr != null:
		wheels_found += 1
	if _wheel_rl != null:
		wheels_found += 1
	if _wheel_rr != null:
		wheels_found += 1
	print("[Vanguard GT-X] Loaded: %d meshes | Car_Body=%s | Door_FL=%s | Wheels=%d/4" % [
		mesh_count,
		"OK" if _car_body != null else "MISSING",
		"OK" if _car_door_fl != null else "MISSING",
		wheels_found
	])

func _enhance_car_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var mesh: Mesh = mi.mesh
		if mesh != null:
			for s: int in range(mesh.get_surface_count()):
				var orig: Material = mi.get_active_material(s)
				if orig is BaseMaterial3D:
					var mname: String = orig.resource_name
					if mname == "Mat_Headlight_Glow":
						var dup: BaseMaterial3D = orig.duplicate() as BaseMaterial3D
						dup.emission_enabled = true
						dup.emission = Color(0.85, 0.96, 1.0)
						dup.emission_energy_multiplier = 4.2
						mi.set_surface_override_material(s, dup)
						_mat_headlight = dup
					elif mname == "Mat_Taillight_Glow":
						var dup2: BaseMaterial3D = orig.duplicate() as BaseMaterial3D
						dup2.emission_enabled = true
						dup2.emission = Color(1.0, 0.08, 0.14)
						dup2.emission_energy_multiplier = 2.8
						mi.set_surface_override_material(s, dup2)
						_mat_taillight = dup2
					elif mname == "Mat_Underglow":
						var dup3: BaseMaterial3D = orig.duplicate() as BaseMaterial3D
						dup3.emission_enabled = true
						dup3.emission = Color(0.0, 0.85, 1.0)
						dup3.emission_energy_multiplier = 3.2
						mi.set_surface_override_material(s, dup3)
						_mat_underglow = dup3
					elif mname == "Mat_Intake_Glow":
						var dup4: BaseMaterial3D = orig.duplicate() as BaseMaterial3D
						dup4.emission_enabled = true
						dup4.emission = Color(0.0, 0.72, 1.0)
						dup4.emission_energy_multiplier = 2.6
						mi.set_surface_override_material(s, dup4)
						_mat_intake = dup4
	for child: Node in node.get_children():
		_enhance_car_materials(child)

func _build_car_lights() -> void:
	_car_headlight_nodes.clear()
	var beam_mesh: CylinderMesh = CylinderMesh.new()
	beam_mesh.top_radius = 0.12
	beam_mesh.bottom_radius = 1.85
	beam_mesh.height = 13.5
	beam_mesh.radial_segments = 14

	var beam_mat: StandardMaterial3D = StandardMaterial3D.new()
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.albedo_color = Color(0.65, 0.92, 1.0, 0.12)
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var sides: Array[float] = [0.66, -0.66]
	for sx: float in sides:
		var spot: SpotLight3D = SpotLight3D.new()
		spot.light_color = Color(0.86, 0.96, 1.0)
		spot.light_energy = 16.0
		spot.spot_range = 58.0
		spot.spot_angle = 32.0
		spot.spot_attenuation = 1.3
		spot.shadow_enabled = false
		spot.position = Vector3(sx, 0.58, 2.08)
		# SpotLight3D points along -Z, car nose is +Z -> rotate 180 deg around Y and tilt slightly down
		spot.rotation = Vector3(deg_to_rad(-6.0), PI, 0.0)
		_car_body.add_child(spot)
		_car_headlight_nodes.append(spot)

		var cone: MeshInstance3D = MeshInstance3D.new()
		cone.mesh = beam_mesh
		cone.material_override = beam_mat
		cone.position = Vector3(sx, 0.50, 2.15 + 6.75)
		cone.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_car_body.add_child(cone)
		_car_headlight_nodes.append(cone)

	_car_underglow_light = OmniLight3D.new()
	_car_underglow_light.light_color = Color(0.0, 0.84, 1.0)
	_car_underglow_light.light_energy = 3.6
	_car_underglow_light.omni_range = 7.5
	_car_underglow_light.shadow_enabled = false
	_car_underglow_light.position = Vector3(0.0, 0.24, 0.0)
	_car_body.add_child(_car_underglow_light)
	_apply_car_lights()

func _apply_car_lights() -> void:
	for n: Node3D in _car_headlight_nodes:
		if is_instance_valid(n):
			n.visible = _car_lights_on
	if is_instance_valid(_car_underglow_light):
		_car_underglow_light.visible = _car_lights_on
	if _mat_headlight != null:
		_mat_headlight.emission_energy_multiplier = 4.2 if _car_lights_on else 0.4
	if _mat_underglow != null:
		_mat_underglow.emission_energy_multiplier = 3.2 if _car_lights_on else 0.3
	if _mat_intake != null:
		_mat_intake.emission_energy_multiplier = 2.6 if _car_lights_on else 0.3

# ============================================================================
# Interactive Storefront Doors (All 62 V10_Bay_* entrances)
# ============================================================================
func _on_district_ready() -> void:
	_try_build_doors_from_district()

func _try_build_doors_from_district() -> void:
	if _doors_built or _district == null:
		return
	var bays_var: Variant = _district.get("shop_bays")
	if not (bays_var is Array):
		return
	var bays: Array = bays_var as Array
	if bays.is_empty():
		return
	_doors_built = true
	_doors.clear()

	var doors_container: Node3D = Node3D.new()
	doors_container.name = "InteractiveShopDoors"
	add_child(doors_container)

	var leaf_w: float = 1.08
	var leaf_h: float = 2.22

	var frame_mat: StandardMaterial3D = StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.24, 0.28, 0.34)
	frame_mat.metallic = 0.78
	frame_mat.roughness = 0.24

	var handle_mat: StandardMaterial3D = StandardMaterial3D.new()
	handle_mat.albedo_color = Color(0.88, 0.92, 0.96)
	handle_mat.metallic = 0.92
	handle_mat.roughness = 0.14

	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.albedo_color = Color(0.68, 0.86, 0.96, 0.28)
	glass_mat.roughness = 0.04
	glass_mat.metallic = 0.14
	glass_mat.metallic_specular = 0.95
	glass_mat.clearcoat_enabled = true
	glass_mat.clearcoat = 0.9
	glass_mat.clearcoat_roughness = 0.04
	glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

	var pane_mesh: BoxMesh = BoxMesh.new()
	pane_mesh.size = Vector3(leaf_w - 0.12, leaf_h - 0.20, 0.022)
	var stile_mesh: BoxMesh = BoxMesh.new()
	stile_mesh.size = Vector3(0.06, leaf_h, 0.055)
	var rail_b_mesh: BoxMesh = BoxMesh.new()
	rail_b_mesh.size = Vector3(leaf_w, 0.14, 0.055)
	var rail_m_mesh: BoxMesh = BoxMesh.new()
	rail_m_mesh.size = Vector3(leaf_w, 0.05, 0.055)
	var rail_t_mesh: BoxMesh = BoxMesh.new()
	rail_t_mesh.size = Vector3(leaf_w, 0.07, 0.055)
	var handle_mesh: CylinderMesh = CylinderMesh.new()
	handle_mesh.top_radius = 0.014
	handle_mesh.bottom_radius = 0.014
	handle_mesh.height = 0.42
	handle_mesh.radial_segments = 8
	var led_mesh: BoxMesh = BoxMesh.new()
	led_mesh.size = Vector3(0.46, 0.03, 0.035)

	for item: Variant in bays:
		if not (item is Node3D):
			continue
		var bay: Node3D = item as Node3D
		var bay_xf: Transform3D = bay.global_transform
		var w_pos: Vector3 = bay_xf * Vector3(0.0, 0.0, -0.52)
		var out_vec: Vector3 = (bay_xf.basis * Vector3(0.0, 0.0, -1.0)).normalized()

		var root: Node3D = Node3D.new()
		root.position = Vector3(w_pos.x, w_pos.y + 0.04, w_pos.z)
		root.rotation.y = atan2(out_vec.x, out_vec.z)
		doors_container.add_child(root)

		var led_mat: StandardMaterial3D = StandardMaterial3D.new()
		led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		led_mat.albedo_color = Color(0.22, 0.85, 1.0)
		var led: MeshInstance3D = MeshInstance3D.new()
		led.mesh = led_mesh
		led.material_override = led_mat
		led.position = Vector3(0.0, 2.27, 0.04)
		led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(led)

		var hinge: Node3D = Node3D.new()
		hinge.position = Vector3(-0.54, 0.0, 0.0)
		root.add_child(hinge)

		var pane: MeshInstance3D = MeshInstance3D.new()
		pane.mesh = pane_mesh
		pane.material_override = glass_mat
		pane.position = Vector3(leaf_w * 0.5, leaf_h * 0.5 + 0.02, 0.0)
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hinge.add_child(pane)

		var stile_l: MeshInstance3D = MeshInstance3D.new()
		stile_l.mesh = stile_mesh
		stile_l.material_override = frame_mat
		stile_l.position = Vector3(0.03, leaf_h * 0.5, 0.0)
		hinge.add_child(stile_l)

		var stile_r: MeshInstance3D = MeshInstance3D.new()
		stile_r.mesh = stile_mesh
		stile_r.material_override = frame_mat
		stile_r.position = Vector3(leaf_w - 0.03, leaf_h * 0.5, 0.0)
		hinge.add_child(stile_r)

		var rail_b: MeshInstance3D = MeshInstance3D.new()
		rail_b.mesh = rail_b_mesh
		rail_b.material_override = frame_mat
		rail_b.position = Vector3(leaf_w * 0.5, 0.07, 0.0)
		hinge.add_child(rail_b)

		var rail_m: MeshInstance3D = MeshInstance3D.new()
		rail_m.mesh = rail_m_mesh
		rail_m.material_override = frame_mat
		rail_m.position = Vector3(leaf_w * 0.5, 1.04, 0.0)
		hinge.add_child(rail_m)

		var rail_t: MeshInstance3D = MeshInstance3D.new()
		rail_t.mesh = rail_t_mesh
		rail_t.material_override = frame_mat
		rail_t.position = Vector3(leaf_w * 0.5, leaf_h - 0.035, 0.0)
		hinge.add_child(rail_t)

		var h_out: MeshInstance3D = MeshInstance3D.new()
		h_out.mesh = handle_mesh
		h_out.material_override = handle_mat
		h_out.position = Vector3(leaf_w - 0.14, 1.06, 0.055)
		hinge.add_child(h_out)

		var h_in: MeshInstance3D = MeshInstance3D.new()
		h_in.mesh = handle_mesh
		h_in.material_override = handle_mat
		h_in.position = Vector3(leaf_w - 0.14, 1.06, -0.055)
		hinge.add_child(h_in)

		for dm: MeshInstance3D in [led, pane, stile_l, stile_r, rail_b, rail_m, rail_t, h_out, h_in]:
			dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			dm.visibility_range_end = 70.0
			dm.visibility_range_end_margin = 5.0
			dm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

		var pretty: String = str(SHOP_BAY_NAMES.get(bay.name, bay.name.replace("V10_Bay_", "")))
		_doors.append({
			"name": pretty,
			"root": root,
			"hinge": hinge,
			"led_mat": led_mat,
			"pos": root.position,
			"is_open": false,
			"angle": 0.0,
			"target": 0.0,
		})

	print("[ShopDoors] Built %d interactive storefront doors" % _doors.size())

# ============================================================================
# Input Handling (Pointer Lock without RMB + Physical Keycodes RU/EN)
# ============================================================================
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			var pk: Key = ke.physical_keycode
			if pk == KEY_J or pk == KEY_ESCAPE:
				if _app_state == "playing":
					_enter_pause_menu()
					get_viewport().set_input_as_handled()
					return
				elif _app_state == "paused":
					if _weather != null and bool(_weather.get("panel_open")):
						_weather.call("close_panel")
					else:
						_resume_game()
					get_viewport().set_input_as_handled()
					return

			if _app_state != "playing":
				return

			if pk == KEY_V:
				_toggle_freecam()
			elif pk == KEY_F and _control_mode == "player" and _action_state == "normal":
				_toggle_jetpack()
			elif pk == KEY_C and _control_mode == "player" and _action_state == "normal" and not _jetpack_on:
				_player_crouch = not _player_crouch
			elif pk == KEY_G and _control_mode == "player" and _action_state == "normal" and not _jetpack_on:
				_trigger_emote()
			elif pk == KEY_L:
				_car_lights_on = not _car_lights_on
				_apply_car_lights()
			elif pk == KEY_R:
				_summon_car_near_player()
			elif pk == KEY_E:
				_handle_interact()
			elif pk == KEY_1:
				teleport_to_preset_index(0)
			elif pk == KEY_2:
				teleport_to_preset_index(1)
			elif pk == KEY_3:
				teleport_to_preset_index(2)
			elif pk == KEY_4:
				teleport_to_preset_index(3)
			elif pk == KEY_5:
				teleport_to_preset_index(4)

	elif event is InputEventMouseMotion and _app_state == "playing":
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			add_look_delta(mm.relative)

	elif event is InputEventMouseButton and _app_state == "playing":
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_cam_dist = clampf(_cam_dist - 0.5, 2.2, 12.0)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_cam_dist = clampf(_cam_dist + 0.5, 2.2, 12.0)
			elif mb.button_index == MOUSE_BUTTON_LEFT and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func add_look_delta(delta_px: Vector2) -> void:
	_cam_yaw -= delta_px.x * _mouse_sens
	_cam_pitch = clampf(_cam_pitch - delta_px.y * _mouse_sens, -1.25, 1.15)

func _toggle_freecam() -> void:
	if _control_mode == "freecam":
		_control_mode = "car" if _action_state == "in_car" else "player"
	else:
		_control_mode = "freecam"
		if _cam != null:
			_freecam_pos = _cam.global_position

func _toggle_jetpack() -> void:
	_jetpack_on = not _jetpack_on
	_player_crouch = false
	if _jetpack_on:
		_player_on_ground = false
		if _player_root.position.y < 0.35:
			_player_root.position.y = 0.35
		_player_vel.y = 2.6
		_play_anim("Jetpack_Hover", true)
	for cone: MeshInstance3D in _jetpack_cones:
		cone.visible = _jetpack_on
	if _jetpack_light != null:
		_jetpack_light.visible = _jetpack_on

func _trigger_emote() -> void:
	var em: String = EMOTE_ANIMS[_emote_idx]
	_emote_idx = (_emote_idx + 1) % EMOTE_ANIMS.size()
	_action_state = "emote"
	_action_timer = 1.65
	_play_anim(em, true)

func _summon_car_near_player() -> void:
	if _car_root == null or _player_root == null:
		return
	if _control_mode == "car":
		return
	var fwd: Vector3 = Vector3(sin(_cam_yaw), 0.0, cos(_cam_yaw)).normalized()
	_car_root.position = Vector3(_player_root.position.x + fwd.x * 4.5, 0.0, _player_root.position.z + fwd.z * 4.5)
	_car_root.rotation.y = _cam_yaw + PI * 0.5
	_car_speed = 0.0
	_car_steer = 0.0

func _handle_interact() -> void:
	if _control_mode == "car" and _action_state == "in_car":
		_start_exit_car()
		return
	if _control_mode != "player" or _action_state != "normal":
		return

	# Priority 1: Enter Vanguard GT-X if within 4.4m
	if _car_root != null and _player_root != null:
		var d_car: float = _player_root.position.distance_to(_car_root.position)
		if d_car < 4.4:
			_start_enter_car()
			return

	# Priority 2: Nearest storefront door within 3.6m
	if _nearest_door_idx >= 0 and _nearest_door_idx < _doors.size():
		var d: Dictionary = _doors[_nearest_door_idx]
		var now_open: bool = not bool(d["is_open"])
		d["is_open"] = now_open
		d["target"] = deg_to_rad(95.0) if now_open else 0.0
		var led_mat: StandardMaterial3D = d["led_mat"] as StandardMaterial3D
		if led_mat != null:
			led_mat.albedo_color = Color(0.18, 1.0, 0.55) if now_open else Color(0.22, 0.85, 1.0)
		_doors[_nearest_door_idx] = d
		if not _jetpack_on:
			_action_state = "opening_door"
			_action_timer = 0.72
			_play_anim("Open_Door", true)

func _start_enter_car() -> void:
	if _jetpack_on:
		_toggle_jetpack()
	_player_crouch = false
	_action_state = "entering_car"
	_action_timer = 0.75
	_car_door_target = 1.08
	# Place character beside driver door facing car
	var door_side: Vector3 = _car_root.global_transform * Vector3(1.55, 0.0, -0.35)
	_player_root.position = Vector3(door_side.x, 0.0, door_side.z)
	_player_root.rotation.y = _car_root.rotation.y - PI * 0.5
	_play_anim("Enter_Car", true)

func _finish_enter_car() -> void:
	_action_state = "in_car"
	_control_mode = "car"
	_car_door_target = 0.0
	if _player_root.get_parent() != _car_body:
		_player_root.get_parent().remove_child(_player_root)
		_car_body.add_child(_player_root)
	_player_root.position = Vector3(0.37, -0.09, -0.38)
	_player_root.rotation = Vector3.ZERO
	_play_anim("Drive_Car", true)
	_cam_yaw = _car_root.rotation.y + PI
	_cam_pitch = -0.18

func _start_exit_car() -> void:
	_car_speed = 0.0
	_car_door_target = 1.08
	_action_state = "exiting_car"
	_action_timer = 0.65
	if _player_root.get_parent() != self:
		_player_root.get_parent().remove_child(_player_root)
		add_child(_player_root)
	var exit_pos: Vector3 = _car_root.global_transform * Vector3(1.75, 0.0, -0.35)
	_player_root.position = Vector3(exit_pos.x, 0.0, exit_pos.z)
	_player_root.rotation.y = _car_root.rotation.y + PI * 0.5
	_control_mode = "player"
	_play_anim("Exit_Car", true)

# ============================================================================
# Main Loop
# ============================================================================
func _process(delta: float) -> void:
	_update_honest_fps(delta)
	_update_doors(delta)

	if _app_state == "menu":
		_update_menu_camera(delta)
		_update_hud()
		return

	if _app_state == "paused":
		_update_hud()
		return

	# Playing
	_update_car(delta)
	if _control_mode == "player":
		_update_player(delta)
		_update_third_person_camera(delta)
	elif _control_mode == "car":
		_update_car_camera(delta)
	elif _control_mode == "freecam":
		_update_freecam(delta)

	_update_hud()

func _update_honest_fps(delta: float) -> void:
	var now_us: int = Time.get_ticks_usec()
	_fps_frame_times.append(now_us)
	var cutoff: int = now_us - 1000000
	while not _fps_frame_times.is_empty() and _fps_frame_times[0] < cutoff:
		_fps_frame_times.pop_front()
	_fps_update_accum += delta
	if _fps_update_accum >= 0.25:
		_fps_update_accum = 0.0
		_honest_fps = float(_fps_frame_times.size())
		if _fps_label != null:
			var mode_str: String = "Пешком"
			if _app_state == "menu":
				mode_str = "Главное меню"
			elif _app_state == "paused":
				mode_str = "Пауза"
			elif _control_mode == "car":
				mode_str = "Vanguard GT-X"
			elif _control_mode == "freecam":
				mode_str = "Свободная камера"
			elif _jetpack_on:
				mode_str = "Джетпак"
			var lim_str: String = "Без лим."
			if _cam != null and _cam.has_method("get_fps_limit_label"):
				lim_str = str(_cam.call("get_fps_limit_label"))
			_fps_label.text = "FPS: %d (%s)  |  %s" % [int(_honest_fps), lim_str, mode_str]

func _update_doors(delta: float) -> void:
	var do_scan: bool = false
	_door_scan_accum += delta
	if _door_scan_accum >= 0.10:
		_door_scan_accum = 0.0
		do_scan = true

	var best_dist_sq: float = 12.96 # 3.6 * 3.6
	var scan_player: bool = do_scan and _control_mode == "player" and _player_root != null
	var ppos: Vector3 = _player_root.position if scan_player else Vector3.ZERO
	if do_scan:
		_nearest_door_idx = -1

	var step_t: float = clampf(delta * 6.5, 0.0, 1.0)
	for i: int in range(_doors.size()):
		var d: Dictionary = _doors[i]
		var ang: float = float(d["angle"])
		var tgt: float = float(d["target"])
		if absf(ang - tgt) > 0.002:
			ang = lerpf(ang, tgt, step_t)
			d["angle"] = ang
			var hinge: Node3D = d["hinge"] as Node3D
			if hinge != null:
				hinge.rotation.y = ang
		if scan_player:
			var dist_sq: float = ppos.distance_squared_to(d["pos"] as Vector3)
			if dist_sq < best_dist_sq:
				best_dist_sq = dist_sq
				_nearest_door_idx = i

func _update_menu_camera(delta: float) -> void:
	if _cam == null:
		return
	_menu_angle += delta * 0.055
	var center: Vector3 = Vector3(35.0, 16.0, 15.0)
	var radius: float = 165.0
	var cam_pos: Vector3 = Vector3(
		center.x + cos(_menu_angle) * radius,
		56.0 + sin(_menu_angle * 1.4) * 6.0,
		center.z + sin(_menu_angle) * radius
	)
	_cam.fov = 56.0
	_cam.global_position = cam_pos
	_cam.look_at(center, Vector3.UP)

	# Aim low golden sun right behind the district into the camera for cinematic god-rays!
	if _sun != null:
		var to_cam: Vector3 = (cam_pos - center).normalized()
		var sun_from: Vector3 = center - to_cam * 240.0 + Vector3(0.0, 52.0, 0.0)
		_sun.global_position = sun_from
		_sun.look_at(cam_pos, Vector3.UP)
		_sun.light_color = Color(1.0, 0.84, 0.56, 1.0)
		_sun.light_energy = 2.15
		_sun.light_volumetric_fog_energy = 9.5

func _update_player(delta: float) -> void:
	if _player_root == null:
		return

	if _action_state == "entering_car":
		_action_timer -= delta
		if _action_timer <= 0.0:
			_finish_enter_car()
		return
	elif _action_state == "exiting_car":
		_action_timer -= delta
		if _action_timer <= 0.0:
			_action_state = "normal"
			_car_door_target = 0.0
			_play_anim("Idle_Breathe")
		return
	elif _action_state == "opening_door" or _action_state == "emote":
		_action_timer -= delta
		if _action_timer <= 0.0:
			_action_state = "normal"
		return

	var fwd_in: float = 0.0
	var right_in: float = 0.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		fwd_in += 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		fwd_in -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		right_in += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		right_in -= 1.0

	var sprint: bool = Input.is_physical_key_pressed(KEY_SHIFT)

	# Camera-relative horizontal basis (cam looks along -Z of cam_yaw)
	var cam_fwd: Vector3 = Vector3(-sin(_cam_yaw), 0.0, -cos(_cam_yaw)).normalized()
	var cam_right: Vector3 = Vector3(cos(_cam_yaw), 0.0, -sin(_cam_yaw)).normalized()
	var move_dir: Vector3 = cam_fwd * fwd_in + cam_right * right_in
	var has_move: bool = move_dir.length_squared() > 0.001
	if has_move:
		move_dir = move_dir.normalized()
		var target_yaw: float = atan2(move_dir.x, move_dir.z)
		_player_yaw = lerp_angle(_player_yaw, target_yaw, clampf(delta * 10.0, 0.0, 1.0))
		_player_root.rotation.y = _player_yaw

	if _jetpack_on:
		var jet_spd: float = 22.0 if sprint else 11.5
		var horiz_vel: Vector3 = move_dir * jet_spd if has_move else Vector3.ZERO
		var vert_in: float = 0.0
		if Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_E):
			vert_in += 1.0
		if Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_Q):
			vert_in -= 1.0
		_player_vel.x = lerpf(_player_vel.x, horiz_vel.x, clampf(delta * 5.0, 0.0, 1.0))
		_player_vel.z = lerpf(_player_vel.z, horiz_vel.z, clampf(delta * 5.0, 0.0, 1.0))
		_player_vel.y = lerpf(_player_vel.y, vert_in * (12.0 if sprint else 7.0), clampf(delta * 5.5, 0.0, 1.0))
		_player_root.position += _player_vel * delta
		if _player_root.position.y < 0.0:
			_player_root.position.y = 0.0
			_player_vel.y = 0.0
		# Dynamic forward tilt & jetpack flame pulse
		var target_pitch: float = (0.34 if sprint else 0.20) if has_move else 0.0
		_player_model.rotation.x = lerpf(_player_model.rotation.x, target_pitch, clampf(delta * 6.0, 0.0, 1.0))
		var pulse: float = (1.35 if sprint else 0.95) + sin(float(Time.get_ticks_msec()) * 0.03) * 0.16
		for cone: MeshInstance3D in _jetpack_cones:
			cone.scale = Vector3(1.0, pulse, 1.0)
		_play_anim("Jetpack_Hover")
		return

	# Foot locomotion
	_player_model.rotation.x = lerpf(_player_model.rotation.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
	var max_spd: float = 1.9 if _player_crouch else (7.8 if sprint else 3.4)
	if has_move:
		_player_vel.x = lerpf(_player_vel.x, move_dir.x * max_spd, clampf(delta * 10.0, 0.0, 1.0))
		_player_vel.z = lerpf(_player_vel.z, move_dir.z * max_spd, clampf(delta * 10.0, 0.0, 1.0))
	else:
		_player_vel.x = lerpf(_player_vel.x, 0.0, clampf(delta * 12.0, 0.0, 1.0))
		_player_vel.z = lerpf(_player_vel.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	if _player_on_ground and Input.is_physical_key_pressed(KEY_SPACE):
		_player_vel.y = 6.4
		_player_on_ground = false
		_player_crouch = false
		_play_anim("Jump", true)

	if not _player_on_ground:
		_player_vel.y -= 17.5 * delta

	_player_root.position += _player_vel * delta
	if _player_root.position.y <= 0.0:
		_player_root.position.y = 0.0
		_player_vel.y = 0.0
		_player_on_ground = true

	if _player_on_ground:
		var spd: float = Vector2(_player_vel.x, _player_vel.z).length()
		if _player_crouch:
			_play_anim("Crouch_Walk" if spd > 0.35 else "Crouch_Idle")
		elif spd > 5.8:
			_play_anim("Sprint_Jet")
		elif spd > 3.6:
			_play_anim("Run")
		elif spd > 0.35:
			_play_anim("Walk")
		else:
			_play_anim("Idle_Breathe")

func _update_car(delta: float) -> void:
	if _car_root == null:
		return

	# Smooth Door_FL animation
	_car_door_angle = lerpf(_car_door_angle, _car_door_target, clampf(delta * 7.5, 0.0, 1.0))
	if _car_door_fl != null:
		_car_door_fl.rotation.y = _car_door_angle

	var driving: bool = (_control_mode == "car" and _action_state == "in_car")
	var throttle: float = 0.0
	var brake_in: float = 0.0
	var steer_in: float = 0.0
	var drift_in: bool = false
	if driving:
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			throttle = 1.0
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			brake_in = 1.0
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			steer_in += 1.0
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			steer_in -= 1.0
		drift_in = Input.is_physical_key_pressed(KEY_SPACE)

	_car_drifting = drift_in and absf(_car_speed) > 8.0
	_car_braking = (brake_in > 0.0 and _car_speed > 1.0) or (drift_in and absf(_car_speed) > 2.0)

	var max_fwd: float = 67.0 # ~241 km/h
	var max_rev: float = -18.0
	var long_acc: float = 0.0
	if throttle > 0.0:
		var boost: float = 1.28 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0
		var ratio: float = clampf(1.0 - maxf(0.0, _car_speed) / max_fwd, 0.14, 1.0)
		long_acc = 22.0 * boost * ratio
	elif brake_in > 0.0:
		if _car_speed > 0.8:
			long_acc = -34.0
		else:
			long_acc = -11.5
	else:
		# Natural rolling drag
		long_acc = -_car_speed * 0.55

	if _car_drifting:
		long_acc -= signf(_car_speed) * 6.5

	_car_speed = clampf(_car_speed + long_acc * delta, max_rev, max_fwd)
	if absf(_car_speed) < 0.06 and throttle == 0.0 and brake_in == 0.0:
		_car_speed = 0.0

	var speed_factor: float = clampf(absf(_car_speed) / 14.0, 0.0, 1.0)
	var high_spd_damp: float = lerpf(1.0, 0.42, clampf(absf(_car_speed) / max_fwd, 0.0, 1.0))
	var max_steer: float = 0.52 * high_spd_damp
	_car_steer = lerpf(_car_steer, steer_in * max_steer, clampf(delta * 8.0, 0.0, 1.0))

	if absf(_car_speed) > 0.1:
		var turn_rate: float = _car_steer * (2.65 if _car_drifting else 2.05) * speed_factor * (1.0 if _car_speed >= 0.0 else -1.0)
		_car_root.rotation.y += turn_rate * delta

	var fwd_car: Vector3 = Vector3(sin(_car_root.rotation.y), 0.0, cos(_car_root.rotation.y))
	_car_root.position += fwd_car * _car_speed * delta
	_car_root.position.y = 0.0

	# Suspension body roll & pitch
	var target_roll: float = -_car_steer * clampf(_car_speed / 28.0, -1.0, 1.0) * (0.095 if _car_drifting else 0.055)
	var target_pitch: float = clampf(-long_acc * 0.0016, -0.045, 0.045)
	_car_roll = lerpf(_car_roll, target_roll, clampf(delta * 7.0, 0.0, 1.0))
	_car_pitch = lerpf(_car_pitch, target_pitch, clampf(delta * 7.0, 0.0, 1.0))
	if _car_body != null and _car_body != _car_model:
		_car_body.rotation.z = _car_roll
		_car_body.rotation.x = _car_pitch

	# Wheel spin & front steering
	_car_wheel_spin += (_car_speed / 0.36) * delta
	if _wheel_fl != null:
		_wheel_fl.rotation = Vector3(_car_wheel_spin, _car_steer, 0.0)
	if _wheel_fr != null:
		_wheel_fr.rotation = Vector3(_car_wheel_spin, _car_steer, 0.0)
	if _wheel_rl != null:
		_wheel_rl.rotation = Vector3(_car_wheel_spin, 0.0, 0.0)
	if _wheel_rr != null:
		_wheel_rr.rotation = Vector3(_car_wheel_spin, 0.0, 0.0)

	# Brake taillight flare
	if _mat_taillight != null:
		_mat_taillight.emission_energy_multiplier = 7.5 if _car_braking else (2.8 if _car_lights_on else 0.7)

func _update_third_person_camera(delta: float) -> void:
	if _cam == null or _player_root == null:
		return
	var pivot: Vector3 = _player_root.position + Vector3(0.0, 1.52 if not _player_crouch else 1.12, 0.0)
	var offset: Vector3 = Vector3(
		sin(_cam_yaw) * cos(_cam_pitch),
		-sin(_cam_pitch),
		cos(_cam_yaw) * cos(_cam_pitch)
	) * _cam_dist
	var target_pos: Vector3 = pivot + offset
	if target_pos.y < 0.35:
		target_pos.y = 0.35
	_cam.fov = lerpf(_cam.fov, 64.0 if _jetpack_on else 60.0, clampf(delta * 5.0, 0.0, 1.0))
	_cam.global_position = _cam.global_position.lerp(target_pos, clampf(delta * 14.0, 0.0, 1.0))
	_cam.look_at(pivot, Vector3.UP)

func _update_car_camera(delta: float) -> void:
	if _cam == null or _car_root == null:
		return
	var speed_ratio: float = clampf(absf(_car_speed) / 67.0, 0.0, 1.0)
	var target_fov: float = lerpf(62.0, 78.0, speed_ratio)
	_cam.fov = lerpf(_cam.fov, target_fov, clampf(delta * 4.5, 0.0, 1.0))

	# Auto-align behind car softly when moving
	if absf(_car_speed) > 2.0:
		var behind_yaw: float = _car_root.rotation.y + PI
		_cam_yaw = lerp_angle(_cam_yaw, behind_yaw, clampf(delta * 2.4, 0.0, 1.0))

	var dist: float = lerpf(6.4, 7.6, speed_ratio)
	var pivot: Vector3 = _car_root.position + Vector3(0.0, 1.45, 0.0)
	var offset: Vector3 = Vector3(
		sin(_cam_yaw) * cos(_cam_pitch),
		-sin(_cam_pitch),
		cos(_cam_yaw) * cos(_cam_pitch)
	) * dist
	var target_pos: Vector3 = pivot + offset
	if target_pos.y < 0.65:
		target_pos.y = 0.65
	_cam.global_position = _cam.global_position.lerp(target_pos, clampf(delta * 10.0, 0.0, 1.0))
	_cam.look_at(pivot, Vector3.UP)

func _update_freecam(delta: float) -> void:
	if _cam == null:
		return
	var dir: Vector3 = Vector3.ZERO
	var basis: Basis = Basis.from_euler(Vector3(_cam_pitch, _cam_yaw, 0.0))
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir -= basis.z
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir += basis.z
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir += basis.x
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir -= basis.x
	if Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE):
		dir += Vector3.UP
	if Input.is_physical_key_pressed(KEY_Q) or Input.is_physical_key_pressed(KEY_CTRL):
		dir -= Vector3.UP
	var spd: float = 52.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 18.0
	if dir.length_squared() > 0.001:
		_freecam_pos += dir.normalized() * spd * delta
	_cam.fov = lerpf(_cam.fov, 60.0, clampf(delta * 6.0, 0.0, 1.0))
	_cam.global_position = _freecam_pos
	_cam.rotation = Vector3(_cam_pitch, _cam_yaw, 0.0)

# ============================================================================
# Menus & Transitions
# ============================================================================
func _enter_main_menu() -> void:
	_app_state = "menu"
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if _weather != null and _weather.has_method("close_panel"):
		_weather.call("close_panel")
	_menu_root.visible = true
	_menu_main_box.visible = true
	_menu_settings_box.visible = false
	_pause_root.visible = false
	_prompt_panel.visible = false
	_speed_panel.visible = false
	_controls_label.visible = false

func _start_singleplayer() -> void:
	_app_state = "playing"
	_menu_root.visible = false
	_pause_root.visible = false
	_controls_label.visible = true
	# Restore normal district sun/weather lighting
	if _sun != null:
		_sun.rotation = _saved_sun_rot
		_sun.light_color = _saved_sun_color
		_sun.light_energy = _saved_sun_energy
	if _weather != null and _weather.has_method("_apply_all"):
		_weather.call("_apply_all")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _enter_pause_menu() -> void:
	_app_state = "paused"
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_pause_root.visible = true
	_pause_main_box.visible = true
	_pause_settings_box.visible = false
	_pause_tp_box.visible = false
	_prompt_panel.visible = false
	_sync_settings_ui()

func _resume_game() -> void:
	if _weather != null and _weather.has_method("close_panel"):
		_weather.call("close_panel")
	_app_state = "playing"
	_pause_root.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func on_weather_panel_closed() -> void:
	if _app_state == "paused":
		_pause_root.visible = true
		_pause_main_box.visible = true

func teleport_to_preset_index(idx: int) -> void:
	var targets: Array[Vector3] = [
		Vector3(1.4, 0.0, 2.0),
		Vector3(135.0, 0.0, 56.0),
		Vector3(-72.0, 0.0, -24.0),
		Vector3(236.0, 0.0, 38.0),
		Vector3(-110.0, 72.0, 155.0),
	]
	var ci: int = clampi(idx, 0, targets.size() - 1)
	var dst: Vector3 = targets[ci]
	if ci == 4:
		_control_mode = "freecam"
		_freecam_pos = dst
		return
	if _control_mode == "car" and _car_root != null:
		_car_root.position = Vector3(dst.x, 0.0, dst.z)
		_car_speed = 0.0
	elif _player_root != null:
		_player_root.position = Vector3(dst.x, 0.0, dst.z)
		_player_vel = Vector3.ZERO
		if _control_mode == "freecam":
			_freecam_pos = dst + Vector3(0.0, 3.0, 0.0)

# ============================================================================
# HUD & Glassmorphic Menus
# ============================================================================
func _update_hud() -> void:
	if _app_state != "playing":
		if _prompt_panel.visible:
			_prompt_panel.visible = false
		if _speed_panel.visible:
			_speed_panel.visible = false
		return

	var ctrl_txt: String = ""
	if _control_mode == "car":
		if not _speed_panel.visible:
			_speed_panel.visible = true
		var kmh: int = int(roundf(absf(_car_speed) * 3.6))
		if kmh != _last_speed_kmh:
			_last_speed_kmh = kmh
			_speed_val_label.text = "%d км/ч" % kmh
		var meta_txt: String = "Vanguard GT-X  •  " + ("ФАРЫ ВКЛ" if _car_lights_on else "ФАРЫ ВЫКЛ")
		if _car_drifting:
			meta_txt += "  |  ДРИФТ"
		elif _car_speed < -0.5:
			meta_txt += "  |  ЗАДНИЙ ХОД"
		if meta_txt != _last_speed_meta:
			_last_speed_meta = meta_txt
			_speed_meta_label.text = meta_txt
		ctrl_txt = "WASD Езда | Shift Форсаж | Space Дрифт | L Фары | E Выйти | V Камера | J/Esc Пауза"
	elif _control_mode == "freecam":
		if _speed_panel.visible:
			_speed_panel.visible = false
		ctrl_txt = "Свободная камера: WASD + E/Q + Shift | V Вернуться к персонажу | 1-5 Места | J/Esc Пауза"
	else:
		if _speed_panel.visible:
			_speed_panel.visible = false
		if _jetpack_on:
			ctrl_txt = "ДЖЕТПАК: WASD Полёт | Space/E Вверх | Ctrl/Q Вниз | Shift Форсаж | F Посадка | J/Esc Пауза"
		else:
			ctrl_txt = "WASD Ходьба | Shift Бег | Space Прыжок | C Присед | F Джетпак | G Эмоции | R Авто | V Камера | J/Esc Пауза"

	if ctrl_txt != _last_controls_text:
		_last_controls_text = ctrl_txt
		_controls_label.text = ctrl_txt

	# Contextual [E] interaction prompt
	var prompt_txt: String = ""
	if _control_mode == "player" and _action_state == "normal":
		if _car_root != null and _player_root != null and _player_root.position.distance_squared_to(_car_root.position) < 19.36:
			prompt_txt = "[E] Сесть в гиперкар Vanguard GT-X"
		elif _nearest_door_idx >= 0 and _nearest_door_idx < _doors.size():
			var d: Dictionary = _doors[_nearest_door_idx]
			var verb: String = "Закрыть дверь" if bool(d["is_open"]) else "Открыть дверь"
			prompt_txt = "[E] %s — %s" % [verb, str(d["name"])]
	if prompt_txt != _last_prompt_text:
		_last_prompt_text = prompt_txt
		_prompt_panel.visible = not prompt_txt.is_empty()
		if not prompt_txt.is_empty():
			_prompt_label.text = prompt_txt

func _make_glass_box(bg: Color, border: Color, radius: int = 14) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb

func _make_btn(text: String, accent: bool = false) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 42)
	b.add_theme_font_size_override("font_size", 15)
	var sb_n: StyleBoxFlat = _make_glass_box(
		Color(0.10, 0.56, 0.88, 0.88) if accent else Color(0.12, 0.16, 0.24, 0.85),
		Color(0.45, 0.88, 1.0, 0.8) if accent else Color(0.45, 0.62, 0.85, 0.35),
		10
	)
	var sb_h: StyleBoxFlat = _make_glass_box(
		Color(0.16, 0.68, 1.0, 0.96) if accent else Color(0.18, 0.25, 0.36, 0.94),
		Color(0.65, 0.95, 1.0, 0.95),
		10
	)
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	b.add_theme_color_override("font_color", Color(0.97, 0.99, 1.0))
	return b

func _build_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 15
	add_child(_ui_layer)

	# 1. Always-visible honest FPS badge (top-left)
	var fps_panel: PanelContainer = PanelContainer.new()
	fps_panel.position = Vector2(14, 14)
	fps_panel.add_theme_stylebox_override("panel", _make_glass_box(Color(0.05, 0.08, 0.13, 0.78), Color(0.35, 0.75, 1.0, 0.38), 10))
	_ui_layer.add_child(fps_panel)

	_fps_label = Label.new()
	_fps_label.text = "FPS: -- | Супонево 3D"
	_fps_label.add_theme_font_size_override("font_size", 14)
	_fps_label.add_theme_color_override("font_color", Color(0.90, 0.97, 1.0))
	fps_panel.add_child(_fps_label)

	# 2. Contextual [E] Prompt (bottom-center)
	_prompt_panel = PanelContainer.new()
	_prompt_panel.visible = false
	_prompt_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt_panel.offset_left = -210
	_prompt_panel.offset_right = 210
	_prompt_panel.offset_top = -108
	_prompt_panel.offset_bottom = -64
	_prompt_panel.add_theme_stylebox_override("panel", _make_glass_box(Color(0.05, 0.10, 0.18, 0.88), Color(0.28, 0.86, 1.0, 0.75), 12))
	_ui_layer.add_child(_prompt_panel)

	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 15)
	_prompt_label.add_theme_color_override("font_color", Color(0.95, 0.99, 1.0))
	_prompt_panel.add_child(_prompt_label)

	# 3. Hypercar Speedometer (bottom-right)
	_speed_panel = PanelContainer.new()
	_speed_panel.visible = false
	_speed_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_speed_panel.offset_left = -260
	_speed_panel.offset_right = -18
	_speed_panel.offset_top = -114
	_speed_panel.offset_bottom = -18
	_speed_panel.add_theme_stylebox_override("panel", _make_glass_box(Color(0.04, 0.08, 0.15, 0.84), Color(0.16, 0.84, 1.0, 0.65), 14))
	_ui_layer.add_child(_speed_panel)

	var spd_vb: VBoxContainer = VBoxContainer.new()
	_speed_panel.add_child(spd_vb)
	_speed_val_label = Label.new()
	_speed_val_label.text = "0 км/ч"
	_speed_val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_speed_val_label.add_theme_font_size_override("font_size", 28)
	_speed_val_label.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	spd_vb.add_child(_speed_val_label)
	_speed_meta_label = Label.new()
	_speed_meta_label.text = "Vanguard GT-X"
	_speed_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_speed_meta_label.add_theme_font_size_override("font_size", 12)
	_speed_meta_label.add_theme_color_override("font_color", Color(0.76, 0.86, 0.95))
	spd_vb.add_child(_speed_meta_label)

	# 4. Bottom controls hint
	_controls_label = Label.new()
	_controls_label.visible = false
	_controls_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_controls_label.offset_left = 18
	_controls_label.offset_right = -18
	_controls_label.offset_top = -32
	_controls_label.offset_bottom = -8
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_controls_label.add_theme_font_size_override("font_size", 12)
	_controls_label.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0, 0.85))
	_ui_layer.add_child(_controls_label)

	# 5. MAIN MENU OVERLAY
	_menu_root = Control.new()
	_menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui_layer.add_child(_menu_root)

	_menu_main_box = PanelContainer.new()
	_menu_main_box.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_menu_main_box.offset_left = 56
	_menu_main_box.offset_right = 410
	_menu_main_box.offset_top = -175
	_menu_main_box.offset_bottom = 175
	_menu_main_box.add_theme_stylebox_override("panel", _make_glass_box(Color(0.05, 0.08, 0.14, 0.78), Color(1.0, 0.84, 0.48, 0.48), 18))
	_menu_root.add_child(_menu_main_box)

	var mvb: VBoxContainer = VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 12)
	_menu_main_box.add_child(mvb)

	var title_lbl: Label = Label.new()
	title_lbl.text = "СУПОНЕВО 3D"
	title_lbl.add_theme_font_size_override("font_size", 32)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	mvb.add_child(title_lbl)

	var sub_lbl: Label = Label.new()
	sub_lbl.text = "EXO-09 Vanguard  •  Гиперкар GT-X  •  62 магазина"
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	mvb.add_child(sub_lbl)

	var play_btn: Button = _make_btn("Одиночный режим", true)
	play_btn.pressed.connect(_start_singleplayer)
	mvb.add_child(play_btn)

	var mset_btn: Button = _make_btn("Настройки", false)
	mset_btn.pressed.connect(func() -> void:
		_menu_main_box.visible = false
		_menu_settings_box.visible = true
		_sync_settings_ui()
	)
	mvb.add_child(mset_btn)

	var quit_btn: Button = _make_btn("Выход", false)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	mvb.add_child(quit_btn)

	_menu_settings_box = _build_settings_panel(func() -> void:
		_menu_settings_box.visible = false
		_menu_main_box.visible = true
	)
	_menu_settings_box.visible = false
	_menu_root.add_child(_menu_settings_box)

	# 6. PAUSE MENU OVERLAY (J / Esc)
	_pause_root = Control.new()
	_pause_root.visible = false
	_pause_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui_layer.add_child(_pause_root)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.04, 0.08, 0.52)
	_pause_root.add_child(dim)

	_pause_main_box = PanelContainer.new()
	_pause_main_box.set_anchors_preset(Control.PRESET_CENTER)
	_pause_main_box.offset_left = -180
	_pause_main_box.offset_right = 180
	_pause_main_box.offset_top = -195
	_pause_main_box.offset_bottom = 195
	_pause_main_box.add_theme_stylebox_override("panel", _make_glass_box(Color(0.06, 0.09, 0.16, 0.90), Color(0.35, 0.80, 1.0, 0.45), 18))
	_pause_root.add_child(_pause_main_box)

	var pvb: VBoxContainer = VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 10)
	_pause_main_box.add_child(pvb)

	var p_title: Label = Label.new()
	p_title.text = "ПАУЗА"
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_title.add_theme_font_size_override("font_size", 24)
	p_title.add_theme_color_override("font_color", Color(0.95, 0.99, 1.0))
	pvb.add_child(p_title)

	var cont_btn: Button = _make_btn("Продолжить", true)
	cont_btn.pressed.connect(_resume_game)
	pvb.add_child(cont_btn)

	var pset_btn: Button = _make_btn("Настройки", false)
	pset_btn.pressed.connect(func() -> void:
		_pause_main_box.visible = false
		_pause_settings_box.visible = true
		_sync_settings_ui()
	)
	pvb.add_child(pset_btn)

	var pweath_btn: Button = _make_btn("Погода и время суток", false)
	pweath_btn.pressed.connect(func() -> void:
		_pause_root.visible = false
		if _weather != null and _weather.has_method("open_panel"):
			_weather.call("open_panel")
	)
	pvb.add_child(pweath_btn)

	var ptp_btn: Button = _make_btn("Точки обзора / Вызвать авто", false)
	ptp_btn.pressed.connect(func() -> void:
		_pause_main_box.visible = false
		_pause_tp_box.visible = true
	)
	pvb.add_child(ptp_btn)

	var pmenu_btn: Button = _make_btn("В главное меню", false)
	pmenu_btn.pressed.connect(_enter_main_menu)
	pvb.add_child(pmenu_btn)

	_pause_settings_box = _build_settings_panel(func() -> void:
		_pause_settings_box.visible = false
		_pause_main_box.visible = true
	)
	_pause_settings_box.visible = false
	_pause_root.add_child(_pause_settings_box)

	# Teleport & Summon Car Subpanel
	_pause_tp_box = PanelContainer.new()
	_pause_tp_box.visible = false
	_pause_tp_box.set_anchors_preset(Control.PRESET_CENTER)
	_pause_tp_box.offset_left = -200
	_pause_tp_box.offset_right = 200
	_pause_tp_box.offset_top = -200
	_pause_tp_box.offset_bottom = 200
	_pause_tp_box.add_theme_stylebox_override("panel", _make_glass_box(Color(0.06, 0.09, 0.16, 0.92), Color(0.35, 0.80, 1.0, 0.45), 18))
	_pause_root.add_child(_pause_tp_box)

	var tpvb: VBoxContainer = VBoxContainer.new()
	tpvb.add_theme_constant_override("separation", 8)
	_pause_tp_box.add_child(tpvb)

	var tp_title: Label = Label.new()
	tp_title.text = "Точки обзора и авто"
	tp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tp_title.add_theme_font_size_override("font_size", 18)
	tpvb.add_child(tp_title)

	var summon_btn: Button = _make_btn("Вызвать гиперкар Vanguard GT-X", true)
	summon_btn.pressed.connect(func() -> void:
		_summon_car_near_player()
		_resume_game()
	)
	tpvb.add_child(summon_btn)

	var loc_names: Array[String] = [
		"к.15 — ПОМАДОМА и Wildberries",
		"к.8 — Пятёрочка и К&Б",
		"3А — Супонево Life (ВкусВилл)",
		"к.11 — Ермолино и ШефПорт",
		"Панорама всего Супонево (свободная камера)"
	]
	for li: int in range(loc_names.size()):
		var lb: Button = _make_btn(loc_names[li], false)
		var idx_copy: int = li
		lb.pressed.connect(func() -> void:
			teleport_to_preset_index(idx_copy)
			_resume_game()
		)
		tpvb.add_child(lb)

	var tp_back: Button = _make_btn("Назад", false)
	tp_back.pressed.connect(func() -> void:
		_pause_tp_box.visible = false
		_pause_main_box.visible = true
	)
	tpvb.add_child(tp_back)

func _build_settings_panel(on_back: Callable) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -230
	panel.offset_right = 230
	panel.offset_top = -245
	panel.offset_bottom = 245
	panel.add_theme_stylebox_override("panel", _make_glass_box(Color(0.06, 0.09, 0.16, 0.92), Color(0.35, 0.80, 1.0, 0.45), 18))

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var hdr: Label = Label.new()
	hdr.text = "Настройки"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 20)
	vb.add_child(hdr)

	var qlbl: Label = Label.new()
	qlbl.text = "Качество графики:"
	qlbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(qlbl)

	var qhb: HBoxContainer = HBoxContainer.new()
	qhb.add_theme_constant_override("separation", 6)
	vb.add_child(qhb)
	var qnames: Array[String] = ["Высокая", "Средняя", "Быстрая"]
	for qi: int in range(qnames.size()):
		var qb: Button = _make_btn(qnames[qi], false)
		qb.custom_minimum_size = Vector2(118, 34)
		var q_copy: int = qi
		qb.pressed.connect(func() -> void:
			if _cam != null and _cam.has_method("set_quality_preset"):
				_cam.call("set_quality_preset", q_copy)
			_sync_settings_ui()
		)
		qhb.add_child(qb)
		_qual_buttons.append(qb)

	var ulbl: Label = Label.new()
	ulbl.text = "Масштаб 3D рендера:"
	ulbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(ulbl)

	var ugrid: GridContainer = GridContainer.new()
	ugrid.columns = 2
	ugrid.add_theme_constant_override("h_separation", 6)
	ugrid.add_theme_constant_override("v_separation", 6)
	vb.add_child(ugrid)
	var unames: Array[String] = [
		"Масштаб 78% (Качество)",
		"Масштаб 70% (Баланс)",
		"Масштаб 60% (Макс FPS)",
		"Нативное (100%)",
	]
	for ui: int in range(unames.size()):
		var ub: Button = _make_btn(unames[ui], false)
		ub.custom_minimum_size = Vector2(195, 32)
		ub.set_meta("upscale_idx", ui)
		var u_copy: int = ui
		ub.pressed.connect(func() -> void:
			if _cam != null and _cam.has_method("set_upscale_preset"):
				_cam.call("set_upscale_preset", u_copy)
			_sync_settings_ui()
		)
		ugrid.add_child(ub)
		_upscale_buttons.append(ub)

	var flbl: Label = Label.new()
	flbl.text = "Лимит FPS:"
	flbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(flbl)

	var fgrid: GridContainer = GridContainer.new()
	fgrid.columns = 3
	fgrid.add_theme_constant_override("h_separation", 6)
	fgrid.add_theme_constant_override("v_separation", 6)
	vb.add_child(fgrid)
	var fmodes: Array[Array] = [
		["unlimited", "Без лим."],
		["60", "60 FPS"],
		["90", "90 FPS"],
		["120", "120 FPS"],
		["144", "144 FPS"],
		["vsync", "VSync"],
	]
	for fm: Array in fmodes:
		var mode_id: String = str(fm[0])
		var mode_lbl: String = str(fm[1])
		var fb: Button = _make_btn(mode_lbl, false)
		fb.custom_minimum_size = Vector2(118, 32)
		fb.set_meta("fps_mode", mode_id)
		fb.pressed.connect(func() -> void:
			if _cam != null and _cam.has_method("set_fps_limit"):
				_cam.call("set_fps_limit", mode_id)
			_sync_settings_ui()
		)
		fgrid.add_child(fb)
		_fps_buttons.append(fb)

	var slbl: Label = Label.new()
	slbl.text = "Чувствительность мыши: 100%"
	slbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(slbl)
	_sens_labels.append(slbl)

	var sld: HSlider = HSlider.new()
	sld.min_value = 0.0010
	sld.max_value = 0.0060
	sld.step = 0.0002
	sld.value = _mouse_sens
	sld.value_changed.connect(func(v: float) -> void:
		_mouse_sens = v
		_sync_settings_ui()
	)
	vb.add_child(sld)
	_sens_sliders.append(sld)

	var back_btn: Button = _make_btn("Назад", true)
	back_btn.pressed.connect(on_back)
	vb.add_child(back_btn)
	return panel

func _sync_settings_ui() -> void:
	var pct: int = int(roundf((_mouse_sens / 0.0026) * 100.0))
	for l: Label in _sens_labels:
		l.text = "Чувствительность мыши: %d%%" % pct
	for s: HSlider in _sens_sliders:
		s.set_value_no_signal(_mouse_sens)
	if _cam != null and _cam.has_method("get_upscale_preset"):
		var cur_u: int = int(_cam.call("get_upscale_preset"))
		for ub: Button in _upscale_buttons:
			var is_sel: bool = int(ub.get_meta("upscale_idx", -1)) == cur_u
			ub.modulate = Color(0.55, 0.95, 1.0, 1.0) if is_sel else Color(1.0, 1.0, 1.0, 0.85)

# ============================================================================
# Tree Helpers
# ============================================================================
func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child: Node in node.get_children():
		var found: AnimationPlayer = _find_animation_player(child)
		if found != null:
			return found
	return null

func _find_node_by_name(node: Node, target_name: String) -> Node3D:
	if node is Node3D and node.name == target_name:
		return node as Node3D
	for child: Node in node.get_children():
		var found: Node3D = _find_node_by_name(child, target_name)
		if found != null:
			return found
	return null

func _count_meshes(node: Node) -> int:
	var c: int = 1 if (node is MeshInstance3D) else 0
	for child: Node in node.get_children():
		c += _count_meshes(child)
	return c
