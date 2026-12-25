extends Node

@export var world_env_path: NodePath = NodePath("../WorldEnvironment")
@export var sun_light_path: NodePath = NodePath("../SunLight")
@export var camera_path: NodePath = NodePath("../FreeCamera")
@export var district_path: NodePath = NodePath("../SuponevoDistrict")
@export var mobile_controls_path: NodePath = NodePath("../MobileControls")

var panel_open: bool = false
var managed_by_game_world: bool = true
var time_hours: float = 15.5
var weather_mode: String = "clear" # clear, cloudy, fog, rain, storm, snow
var cloud_coverage: float = 0.42
var godrays_strength: float = 0.65

var _canvas: CanvasLayer
var _panel: PanelContainer
var _scroll: ScrollContainer
var _content: VBoxContainer
var _mobile_btn: Button
var _hint_label: Label
var _time_slider: HSlider
var _time_val_lbl: Label
var _cloud_slider: HSlider
var _rays_slider: HSlider
var _weather_btns: Dictionary = {}

var _rain_particles: GPUParticles3D
var _snow_particles: GPUParticles3D
var _lightning_timer: float = 4.0
var _lightning_flash: float = 0.0

func _ready() -> void:
	_build_particles()
	_build_ui()
	_apply_all()
	get_viewport().size_changed.connect(_fit_panel)
	call_deferred("_fit_panel")
	call_deferred("_sync_mobile_btn")

func _input(event: InputEvent) -> void:
	if managed_by_game_world:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_J:
			toggle_panel()
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_ESCAPE and panel_open:
			toggle_panel()
			get_viewport().set_input_as_handled()

func open_panel() -> void:
	if not panel_open:
		toggle_panel()

func close_panel() -> void:
	if panel_open:
		toggle_panel()

func toggle_panel() -> void:
	panel_open = not panel_open
	_panel.visible = panel_open
	if panel_open:
		_fit_panel()
		_sync_mobile_btn()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var cam: Node = get_node_or_null(camera_path)
	if cam != null and cam.has_method("set_ui_blocking"):
		cam.set_ui_blocking(panel_open)
	if not panel_open and managed_by_game_world:
		var gw: Node = get_node_or_null("../GameWorld")
		if gw != null and gw.has_method("on_weather_panel_closed"):
			gw.call("on_weather_panel_closed")

func _process(delta: float) -> void:
	# Keep rain & snow particle volumes centered above camera
	var cam := get_node_or_null(camera_path) as Node3D
	if cam != null:
		var target_pos := cam.global_position + Vector3(0.0, 14.0, 0.0)
		if _rain_particles != null:
			_rain_particles.global_position = target_pos
		if _snow_particles != null:
			_snow_particles.global_position = target_pos

	# Storm lightning flashes
	if weather_mode == "storm":
		_lightning_timer -= delta
		if _lightning_timer <= 0.0:
			_lightning_flash = 1.0
			_lightning_timer = randf_range(3.5, 9.5)
		if _lightning_flash > 0.0:
			_lightning_flash = maxf(0.0, _lightning_flash - delta * 4.5)
			_update_sky_lightning(_lightning_flash)
	elif _lightning_flash > 0.0:
		_lightning_flash = 0.0
		_update_sky_lightning(0.0)

func _update_sky_lightning(val: float) -> void:
	var sm := _get_sky_material()
	if sm != null:
		sm.set_shader_parameter("lightning_flash", val)
	var sun := get_node_or_null(sun_light_path) as DirectionalLight3D
	if sun != null and weather_mode == "storm":
		sun.light_energy = 0.35 + val * 2.2

func _get_sky_material() -> ShaderMaterial:
	var we := get_node_or_null(world_env_path) as WorldEnvironment
	if we == null or we.environment == null or we.environment.sky == null:
		return null
	return we.environment.sky.sky_material as ShaderMaterial

func _build_particles() -> void:
	# 1. Rain GPUParticles3D (lightweight for Intel GPU: 1500 droplets)
	_rain_particles = GPUParticles3D.new()
	_rain_particles.name = "RainParticles"
	_rain_particles.amount = 1500
	_rain_particles.lifetime = 1.15
	_rain_particles.emitting = false
	_rain_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_particles.visibility_aabb = AABB(Vector3(-35, -30, -35), Vector3(70, 50, 70))

	var rain_proc := ParticleProcessMaterial.new()
	rain_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_proc.emission_box_extents = Vector3(28.0, 4.0, 28.0)
	rain_proc.direction = Vector3(-0.08, -1.0, 0.05)
	rain_proc.spread = 3.0
	rain_proc.gravity = Vector3(0.0, -24.0, 0.0)
	rain_proc.initial_velocity_min = 14.0
	rain_proc.initial_velocity_max = 19.0
	_rain_particles.process_material = rain_proc

	var rain_mesh := BoxMesh.new()
	rain_mesh.size = Vector3(0.018, 0.65, 0.018)
	var rain_mat := StandardMaterial3D.new()
	rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.albedo_color = Color(0.75, 0.85, 0.98, 0.42)
	rain_mesh.material = rain_mat
	_rain_particles.draw_pass_1 = rain_mesh
	add_child(_rain_particles)

	# 2. Snow GPUParticles3D (1300 gently swirling snowflakes)
	_snow_particles = GPUParticles3D.new()
	_snow_particles.name = "SnowParticles"
	_snow_particles.amount = 1300
	_snow_particles.lifetime = 4.5
	_snow_particles.emitting = false
	_snow_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_snow_particles.visibility_aabb = AABB(Vector3(-35, -30, -35), Vector3(70, 50, 70))

	var snow_proc := ParticleProcessMaterial.new()
	snow_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	snow_proc.emission_box_extents = Vector3(28.0, 5.0, 28.0)
	snow_proc.direction = Vector3(0.15, -1.0, 0.1)
	snow_proc.spread = 28.0
	snow_proc.gravity = Vector3(0.35, -1.8, 0.25)
	snow_proc.initial_velocity_min = 1.2
	snow_proc.initial_velocity_max = 2.6
	snow_proc.turbulence_enabled = true
	snow_proc.turbulence_noise_strength = 1.4
	_snow_particles.process_material = snow_proc

	var snow_mesh := QuadMesh.new()
	snow_mesh.size = Vector2(0.08, 0.08)
	var snow_mat := StandardMaterial3D.new()
	snow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	snow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	snow_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	snow_mat.albedo_color = Color(0.95, 0.97, 1.0, 0.85)
	snow_mesh.material = snow_mat
	_snow_particles.draw_pass_1 = snow_mesh
	add_child(_snow_particles)

func _build_ui() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = 10
	add_child(_canvas)

	# Bottom-left subtle control hint
	_hint_label = Label.new()
	_hint_label.text = "J — Погода / FPS  |  ЛКМ или ПКМ — обзор  |  WASD+E/Q — полёт  |  1-5 — ракурсы  |  O — качество  |  M — сенсорный HUD"
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_label.add_theme_font_size_override("font_size", 13)
	_hint_label.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0, 0.86))
	_hint_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	_hint_label.add_theme_constant_override("shadow_offset_x", 1)
	_hint_label.add_theme_constant_override("shadow_offset_y", 1)
	_hint_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_hint_label.position = Vector2(14, -30)
	_hint_label.visible = not managed_by_game_world
	_canvas.add_child(_hint_label)

	# Compact sleek semi-transparent dark panel (top-left)
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.position = Vector2(18, 18)
	_panel.custom_minimum_size = Vector2(335, 0)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.10, 0.14, 0.86)
	sb.border_color = Color(0.45, 0.62, 0.85, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14
	_panel.add_theme_stylebox_override("panel", sb)
	_canvas.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	# Прокрутка: на маленьком экране телефона панель не вылезает за границы.
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.follow_focus = true
	_panel.add_child(_scroll)
	_content = vb
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(vb)

	# Title row
	var hdr := HBoxContainer.new()
	var title := Label.new()
	title.text = "Погода и время суток — Супонево"
	title.add_theme_font_size_override("font_size", 15)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.pressed.connect(toggle_panel)
	hdr.add_child(close_btn)
	vb.add_child(hdr)

	# Time presets
	var t_lbl := Label.new()
	t_lbl.text = "Время суток:"
	t_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(t_lbl)

	var t_row := HBoxContainer.new()
	t_row.add_theme_constant_override("separation", 6)
	for preset in [["Утро", 7.5], ["День", 14.5], ["Закат", 18.8], ["Ночь", 23.0]]:
		var b := Button.new()
		b.text = preset[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var h_val: float = preset[1]
		b.pressed.connect(func():
			time_hours = h_val
			_time_slider.set_value_no_signal(time_hours)
			_apply_all()
		)
		t_row.add_child(b)
	vb.add_child(t_row)

	# Smooth 0..24h slider
	var ts_row := HBoxContainer.new()
	_time_slider = HSlider.new()
	_time_slider.min_value = 0.0
	_time_slider.max_value = 24.0
	_time_slider.step = 0.1
	_time_slider.value = time_hours
	_time_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_time_slider.value_changed.connect(func(v: float):
		time_hours = v
		_apply_all()
	)
	_time_val_lbl = Label.new()
	_time_val_lbl.custom_minimum_size = Vector2(48, 0)
	_time_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ts_row.add_child(_time_slider)
	ts_row.add_child(_time_val_lbl)
	vb.add_child(ts_row)

	# Weather presets (2 rows x 3 buttons)
	var w_lbl := Label.new()
	w_lbl.text = "Погода:"
	w_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(w_lbl)

	var w_grid := GridContainer.new()
	w_grid.columns = 3
	w_grid.add_theme_constant_override("h_separation", 6)
	w_grid.add_theme_constant_override("v_separation", 6)
	for wp in [
		["Ясно", "clear"], ["Облачно", "cloudy"], ["Туман", "fog"],
		["Дождь", "rain"], ["Гроза", "storm"], ["Снег", "snow"]
	]:
		var b := Button.new()
		b.text = wp[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var wkey: String = wp[1]
		b.pressed.connect(func(): _set_weather_preset(wkey))
		w_grid.add_child(b)
		_weather_btns[wkey] = b
	vb.add_child(w_grid)

	# Cloud coverage slider
	var c_lbl := Label.new()
	c_lbl.text = "Облачность:"
	c_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(c_lbl)
	_cloud_slider = HSlider.new()
	_cloud_slider.min_value = 0.0
	_cloud_slider.max_value = 1.0
	_cloud_slider.step = 0.02
	_cloud_slider.value = cloud_coverage
	_cloud_slider.value_changed.connect(func(v: float):
		cloud_coverage = v
		_apply_all()
	)
	vb.add_child(_cloud_slider)

	# Sun god rays slider
	var r_lbl := Label.new()
	r_lbl.text = "Лучи солнца:"
	r_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(r_lbl)
	_rays_slider = HSlider.new()
	_rays_slider.min_value = 0.0
	_rays_slider.max_value = 1.0
	_rays_slider.step = 0.02
	_rays_slider.value = godrays_strength
	_rays_slider.value_changed.connect(func(v: float):
		godrays_strength = v
		_apply_all()
	)
	vb.add_child(_rays_slider)

	# FPS limit selector
	var f_lbl := Label.new()
	f_lbl.text = "Лимит FPS (по умолчанию без лимита):"
	f_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(f_lbl)

	var f_grid := GridContainer.new()
	f_grid.columns = 3
	f_grid.add_theme_constant_override("h_separation", 6)
	f_grid.add_theme_constant_override("v_separation", 6)
	for fp in [["Без лим.", "unlimited"], ["60 FPS", "60"], ["90 FPS", "90"], ["120 FPS", "120"], ["144 FPS", "144"], ["VSync", "vsync"]]:
		var fb := Button.new()
		fb.text = fp[0]
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var fmode: String = fp[1]
		fb.pressed.connect(func():
			var cam := get_node_or_null(camera_path)
			if cam != null and cam.has_method("set_fps_limit"):
				cam.set_fps_limit(fmode)
		)
		f_grid.add_child(fb)
	vb.add_child(f_grid)

	# Мобильное сенсорное управление (вкл/выкл HUD, то же что клавиша M)
	var m_lbl := Label.new()
	m_lbl.text = "Мобильное управление (клавиша M):"
	m_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(m_lbl)
	_mobile_btn = Button.new()
	_mobile_btn.text = "Сенсорное управление"
	_mobile_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mobile_btn.pressed.connect(func() -> void:
		var mc := get_node_or_null(mobile_controls_path)
		if mc != null and mc.has_method("toggle_hud"):
			mc.call("toggle_hud")
		_sync_mobile_btn()
	)
	vb.add_child(_mobile_btn)

func _sync_mobile_btn() -> void:
	if _mobile_btn == null:
		return
	var mc := get_node_or_null(mobile_controls_path)
	var on: bool = false
	if mc != null and mc.has_method("is_hud_visible"):
		on = bool(mc.call("is_hud_visible"))
	_mobile_btn.text = "Сенсорный HUD: ВКЛ" if on else "Сенсорный HUD: ВЫКЛ"

func is_point_over_panel(pos: Vector2) -> bool:
	if not panel_open or _panel == null or not _panel.visible:
		return false
	return _panel.get_global_rect().has_point(pos)

func _fit_panel() -> void:
	if _panel == null or _scroll == null or _content == null:
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var margin: float = 12.0
	var w: float = clampf(335.0, 240.0, maxf(240.0, vs.x - margin * 2.0))
	w = minf(w, vs.x - margin * 2.0)
	_panel.position = Vector2(margin, margin)
	_panel.custom_minimum_size = Vector2(w, 0)
	var content_h: float = _content.get_combined_minimum_size().y + 30.0
	var max_h: float = maxf(120.0, vs.y - margin * 2.0)
	var h: float = minf(content_h, max_h)
	_scroll.custom_minimum_size = Vector2(w - 30.0, h - 30.0)
	_panel.size = Vector2(w, h)

func _set_weather_preset(wkey: String) -> void:
	weather_mode = wkey
	match wkey:
		"clear":
			cloud_coverage = 0.35
			godrays_strength = 0.65
		"cloudy":
			cloud_coverage = 0.80
			godrays_strength = 0.30
		"fog":
			cloud_coverage = 0.72
			godrays_strength = 0.55
		"rain":
			cloud_coverage = 0.92
			godrays_strength = 0.15
		"storm":
			cloud_coverage = 0.98
			godrays_strength = 0.10
		"snow":
			cloud_coverage = 0.85
			godrays_strength = 0.35
	_cloud_slider.set_value_no_signal(cloud_coverage)
	_rays_slider.set_value_no_signal(godrays_strength)
	_apply_all()

func _apply_all() -> void:
	var hh := int(floor(time_hours)) % 24
	var mm := int(floor((time_hours - floor(time_hours)) * 60.0)) % 60
	if _time_val_lbl != null:
		_time_val_lbl.text = "%02d:%02d" % [hh, mm]

	# Map 0..24h to solar elevation angle (-60 deg at midnight, +52 deg at noon, 0 deg at 6:00 & 19:00)
	var day_angle := ((time_hours - 6.5) / 12.5) * PI
	var elev_deg := sin(day_angle) * 52.0
	var azim_deg := -65.0 + (time_hours / 24.0) * 260.0

	var sun := get_node_or_null(sun_light_path) as DirectionalLight3D
	var we := get_node_or_null(world_env_path) as WorldEnvironment
	var sm := _get_sky_material()
	var district := get_node_or_null(district_path)

	var day_w := clampf((elev_deg + 4.0) / 24.0, 0.0, 1.0)
	var sunset_w := exp(-pow((elev_deg - 4.0) / 10.0, 2.0))
	var night_w := clampf((-elev_deg + 4.0) / 14.0, 0.0, 1.0)

	# Weather modifiers
	var w_dark := 0.12
	var w_fog := 0.08
	var w_sun_mult := 1.0
	var w_wet := 0.0
	var fog_density := 0.0036
	var fog_albedo := Color(1.0, 0.96, 0.88, 1.0)

	match weather_mode:
		"clear":
			w_dark = 0.12; w_fog = 0.06; w_sun_mult = 1.0; w_wet = 0.0; fog_density = 0.0036
		"cloudy":
			w_dark = 0.42; w_fog = 0.22; w_sun_mult = 0.62; w_wet = 0.0; fog_density = 0.0045
		"fog":
			w_dark = 0.35; w_fog = 0.88; w_sun_mult = 0.55; w_wet = 0.25; fog_density = 0.022
			fog_albedo = Color(0.84, 0.88, 0.92, 1.0)
		"rain":
			w_dark = 0.72; w_fog = 0.52; w_sun_mult = 0.38; w_wet = 0.90; fog_density = 0.0095
			fog_albedo = Color(0.72, 0.77, 0.84, 1.0)
		"storm":
			w_dark = 0.92; w_fog = 0.65; w_sun_mult = 0.25; w_wet = 1.00; fog_density = 0.013
			fog_albedo = Color(0.55, 0.60, 0.68, 1.0)
		"snow":
			w_dark = 0.32; w_fog = 0.48; w_sun_mult = 0.68; w_wet = 0.15; fog_density = 0.009
			fog_albedo = Color(0.88, 0.93, 1.0, 1.0)

	if sun != null:
		if elev_deg > -3.0:
			# Daylight / sunset sun (soft & natural — never blinding!)
			sun.rotation_degrees = Vector3(-maxf(elev_deg, 4.0), azim_deg, 0.0)
			var base_col := Color(1.0, 0.94, 0.84).lerp(Color(1.0, 0.62, 0.34), sunset_w * 0.82)
			if weather_mode == "snow":
				base_col = base_col.lerp(Color(0.86, 0.92, 1.0), 0.5)
			sun.light_color = base_col
			sun.light_energy = lerpf(0.25, 1.45, day_w) * w_sun_mult
			sun.light_volumetric_fog_energy = lerpf(0.0, 8.2, godrays_strength) * lerpf(0.4, 1.0, day_w)
		else:
			# Soft cool moonlight at night
			sun.rotation_degrees = Vector3(-32.0, azim_deg + 140.0, 0.0)
			sun.light_color = Color(0.58, 0.72, 0.98)
			sun.light_energy = 0.28 * (1.0 - w_dark * 0.5)
			sun.light_volumetric_fog_energy = 1.4 * godrays_strength

	if sm != null:
		sm.set_shader_parameter("cloud_coverage", cloud_coverage)
		sm.set_shader_parameter("cloud_darkness", w_dark)
		sm.set_shader_parameter("fog_amount", w_fog)
		sm.set_shader_parameter("star_intensity", night_w)
		sm.set_shader_parameter("sky_brightness", lerpf(0.55, 0.90, day_w))
		if sun != null:
			sm.set_shader_parameter("sun_color", sun.light_color)

	if sm != null:
		sm.set_shader_parameter("sun_glow_strength", lerpf(0.25, 0.92, godrays_strength))

	if we != null and we.environment != null:
		var env := we.environment
		env.tonemap_exposure = lerpf(0.78, 0.90, day_w)
		env.ambient_light_sky_contribution = lerpf(0.52, 0.78, day_w)
		env.glow_intensity = lerpf(0.32, 0.60, godrays_strength)
		env.volumetric_fog_enabled = false
		var use_dist_fog: bool = weather_mode in ["fog", "rain", "storm", "snow"]
		env.fog_enabled = use_dist_fog
		if use_dist_fog:
			env.fog_density = clampf(fog_density * 0.45, 0.001, 0.012)
			env.fog_light_color = fog_albedo.lerp(Color(0.22, 0.28, 0.42), night_w * 0.75)

	if _rain_particles != null:
		_rain_particles.emitting = (weather_mode == "rain" or weather_mode == "storm")
		_rain_particles.amount = 1800 if weather_mode == "storm" else 1300
	if _snow_particles != null:
		_snow_particles.emitting = (weather_mode == "snow")

	if district != null:
		if district.has_method("set_rain_wetness"):
			district.set_rain_wetness(w_wet)
		if district.has_method("set_night_emission_boost"):
			district.set_night_emission_boost(night_w)
