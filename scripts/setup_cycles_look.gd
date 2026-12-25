@tool
extends Node3D

@export var reapply_materials: bool = false:
	set(value):
		if value:
			apply_cycles_look()
		reapply_materials = false

var _applied: bool = false
var road_materials: Array[BaseMaterial3D] = []
var emissive_materials: Array[BaseMaterial3D] = []
var _base_road_roughness: Dictionary = {}
var _base_emissive_energy: Dictionary = {}

func _ready() -> void:
	call_deferred("apply_cycles_look")

func apply_cycles_look() -> void:
	var mat_cache: Dictionary = {}
	road_materials.clear()
	emissive_materials.clear()
	_base_road_roughness.clear()
	_base_emissive_energy.clear()

	var stats := {
		"meshes": 0,
		"glass_mats": 0,
		"emissive_mats": 0,
		"road_mats": 0,
		"culled_interiors": 0,
		"culled_small": 0,
		"disabled_lights": 0,
	}
	_process_node(self, mat_cache, stats)
	_applied = true
	print("[CyclesLook V12] Applied: %d meshes | %d triplanar road mats | %d glass | %d emissive | %d culled interiors (55m) | %d culled small props (95m)" % [
		stats["meshes"], stats["road_mats"], stats["glass_mats"], stats["emissive_mats"],
		stats["culled_interiors"], stats["culled_small"]
	])

func set_rain_wetness(wetness: float) -> void:
	# Smoothly lower road roughness & add subtle wet sheen during Rain / Storm
	var w := clampf(wetness, 0.0, 1.0)
	for mat in road_materials:
		if is_instance_valid(mat):
			var base_r: float = _base_road_roughness.get(mat.get_instance_id(), 0.85)
			mat.roughness = lerpf(base_r, 0.16, w)
			mat.metallic = lerpf(0.0, 0.12, w)

func set_night_emission_boost(night_factor: float) -> void:
	# Brighten signs, shop interior LEDs, and street lamps smoothly at night
	var nf := clampf(night_factor, 0.0, 1.0)
	for mat in emissive_materials:
		if is_instance_valid(mat):
			var base_e: float = _base_emissive_energy.get(mat.get_instance_id(), 1.2)
			mat.emission_energy_multiplier = base_e * lerpf(1.0, 2.35, nf)

func _process_node(node: Node, mat_cache: Dictionary, stats: Dictionary) -> void:
	if node is DirectionalLight3D:
		node.visible = false
		stats["disabled_lights"] += 1
	elif node is OmniLight3D or node is SpotLight3D:
		node.shadow_enabled = false
	elif node is MeshInstance3D:
		var mi := node as MeshInstance3D
		stats["meshes"] += 1
		var nlow := mi.name.to_lower()
		var is_interior := (
			nlow.contains("shopinteriormerged")
			or nlow.begins_with("v9_")
			or nlow.contains("shelf_")
			or nlow.contains("fridge_")
			or nlow.contains("checkout")
			or nlow.contains("candybowl")
			or nlow.contains("cctv")
		)
		var is_small_prop := (
			nlow.contains("smallpropsmerged")
			or nlow.contains("smallgreenerymerged")
			or nlow.contains("shtender")
			or nlow.contains("icecream")
			or nlow.contains("vodomat")
			or nlow.contains("manhole")
			or nlow.contains("stormgrate")
			or nlow.contains("bin")
			or nlow.contains("bench")
		)

		var mesh := mi.mesh
		if mesh != null:
			var surf_count := mesh.get_surface_count()
			var all_clear_glass := surf_count > 0
			var has_foliage_or_fence := false
			for s in range(surf_count):
				var orig_mat := mi.get_active_material(s)
				if orig_mat == null:
					all_clear_glass = false
					continue
				var mname := orig_mat.resource_name.to_lower()
				if not _is_clear_shop_glass(mname):
					all_clear_glass = false
				if _is_foliage_or_fence(mname):
					has_foliage_or_fence = true
				var mat_id := orig_mat.get_instance_id()
				var fixed_mat: Material
				if mat_cache.has(mat_id):
					fixed_mat = mat_cache[mat_id]
				else:
					fixed_mat = _upgrade_material(orig_mat, mname, stats)
					mat_cache[mat_id] = fixed_mat
				if fixed_mat != orig_mat:
					mesh.surface_set_material(s, fixed_mat)

			# Visibility culling & shadow optimization for Intel GPU!
			if is_interior:
				mi.visibility_range_end = 55.0
				mi.visibility_range_end_margin = 5.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				stats["culled_interiors"] += 1
			elif is_small_prop:
				mi.visibility_range_end = 95.0
				mi.visibility_range_end_margin = 8.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				stats["culled_small"] += 1
			elif all_clear_glass:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif has_foliage_or_fence:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			else:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	for child in node.get_children():
		_process_node(child, mat_cache, stats)

func _is_clear_shop_glass(mname: String) -> bool:
	return (
		mname.contains("v11_clearshopglass")
		or mname.contains("mat_shop_clearglass")
		or mname.contains("v9_glass_clear")
	)

func _is_foliage_or_fence(mname: String) -> bool:
	return (
		mname.contains("leaf")
		or mname.contains("foliage")
		or mname.contains("fence")
		or mname.contains("bush")
	)

func _is_asphalt_road(mname: String) -> bool:
	return (
		mname.contains("asphalt")
		or mname.contains("mat_rs_parking")
		or mname.contains("road_asphalt")
	)

func _is_sidewalk_paving(mname: String) -> bool:
	return (
		mname.contains("mat_paving")
		or mname.contains("shopwalkwaypaving")
		or mname.contains("sidewalk")
	)

func _upgrade_material(orig: Material, mname: String, stats: Dictionary) -> Material:
	if not (orig is BaseMaterial3D):
		return orig

	if _is_clear_shop_glass(mname):
		var glass := StandardMaterial3D.new()
		glass.resource_name = orig.resource_name
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.albedo_color = Color(0.86, 0.94, 1.0, 0.14)
		glass.roughness = 0.03
		glass.metallic = 0.12
		glass.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		glass.cull_mode = BaseMaterial3D.CULL_DISABLED
		glass.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
		stats["glass_mats"] += 1
		return glass

	var mat := orig.duplicate() as BaseMaterial3D

	if mname.contains("glass_frosted"):
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.92, 0.96, 1.0, 0.55)
		mat.roughness = 0.35
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		stats["glass_mats"] += 1
		return mat

	# World-space triplanar mapping on ALL road asphalt & sidewalk paving -> 0% UV stretching!
	if _is_asphalt_road(mname):
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.22, 0.22, 0.22)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.roughness = clampf(mat.roughness, 0.78, 0.94)
		road_materials.append(mat)
		_base_road_roughness[mat.get_instance_id()] = mat.roughness
		stats["road_mats"] += 1
		return mat

	if _is_sidewalk_paving(mname):
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.38, 0.38, 0.38)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.roughness = clampf(mat.roughness, 0.72, 0.92)
		road_materials.append(mat)
		_base_road_roughness[mat.get_instance_id()] = mat.roughness
		stats["road_mats"] += 1
		return mat

	if mname.contains("mat_res_glass"):
		mat.roughness = 0.08
		mat.metallic = 0.32
		return mat

	# Emissive shop signs, ceiling LEDs, CCTV screens, pharmacy crosses, street lamps
	if (
		mname.contains("signmat")
		or mname.contains("ceilingled")
		or mname.contains("cctv")
		or mname.contains("led_")
		or mname.contains("lamp_glow")
		or mname.contains("beacon")
	):
		mat.emission_enabled = true
		if mat.emission_energy_multiplier < 0.8:
			mat.emission_energy_multiplier = 1.4
		emissive_materials.append(mat)
		_base_emissive_energy[mat.get_instance_id()] = mat.emission_energy_multiplier
		stats["emissive_mats"] += 1
		return mat

	return mat
