@tool
extends Node3D

signal cycles_ready

@export var reapply_materials: bool = false:
	set(value):
		if value:
			apply_cycles_look()
		reapply_materials = false

var _applied: bool = false
var road_materials: Array[BaseMaterial3D] = []
var emissive_materials: Array[BaseMaterial3D] = []
var shop_bays: Array[Node3D] = []
var _base_road_roughness: Dictionary = {}
var _base_emissive_energy: Dictionary = {}
var occluder_box_count: int = 0

func _ready() -> void:
	call_deferred("apply_cycles_look")

func apply_cycles_look() -> void:
	var mat_cache: Dictionary = {}
	road_materials.clear()
	emissive_materials.clear()
	shop_bays.clear()
	_base_road_roughness.clear()
	_base_emissive_energy.clear()
	occluder_box_count = 0

	var occluder_boxes: Array[AABB] = []
	var stats: Dictionary = {
		"meshes": 0,
		"glass_mats": 0,
		"emissive_mats": 0,
		"road_mats": 0,
		"culled_interiors": 0,
		"culled_grass": 0,
		"culled_small": 0,
		"disabled_lights": 0,
		"door_cutouts": 0,
	}
	_process_node(self, mat_cache, stats, false, occluder_boxes)
	_build_building_occluders(occluder_boxes)
	_applied = true
	print("[CyclesLook V12] Applied: %d meshes | %d triplanar road mats | %d glass | %d emissive | %d shop bays (%d door cutouts) | %d interiors | %d grass | %d small props | %d building occluders" % [
		int(stats["meshes"]), int(stats["road_mats"]), int(stats["glass_mats"]), int(stats["emissive_mats"]),
		shop_bays.size(), int(stats["door_cutouts"]), int(stats["culled_interiors"]),
		int(stats["culled_grass"]), int(stats["culled_small"]), occluder_box_count
	])
	cycles_ready.emit()

func set_rain_wetness(wetness: float) -> void:
	var w: float = clampf(wetness, 0.0, 1.0)
	for mat: BaseMaterial3D in road_materials:
		if is_instance_valid(mat):
			var base_r: float = float(_base_road_roughness.get(mat.get_instance_id(), 0.85))
			mat.roughness = lerpf(base_r, 0.16, w)
			mat.metallic = lerpf(0.0, 0.12, w)

func set_night_emission_boost(night_factor: float) -> void:
	var nf: float = clampf(night_factor, 0.0, 1.0)
	for mat: BaseMaterial3D in emissive_materials:
		if is_instance_valid(mat):
			var base_e: float = float(_base_emissive_energy.get(mat.get_instance_id(), 1.2))
			mat.emission_energy_multiplier = base_e * lerpf(1.0, 2.35, nf)

func _process_node(node: Node, mat_cache: Dictionary, stats: Dictionary, in_shop_bay: bool, occluder_boxes: Array[AABB]) -> void:
	var bay_flag: bool = in_shop_bay
	if node is Node3D and node.name.begins_with("V10_Bay_"):
		shop_bays.append(node as Node3D)
		bay_flag = true

	if node is DirectionalLight3D:
		(node as DirectionalLight3D).visible = false
		stats["disabled_lights"] = int(stats["disabled_lights"]) + 1
	elif node is OmniLight3D:
		(node as OmniLight3D).shadow_enabled = false
	elif node is SpotLight3D:
		(node as SpotLight3D).shadow_enabled = false
	elif node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		stats["meshes"] = int(stats["meshes"]) + 1
		mi.ignore_occlusion_culling = false
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

		var nlow: String = mi.name.to_lower()
		var is_interior: bool = (
			nlow.contains("shopinteriormerged")
			or nlow.begins_with("v9_")
			or nlow.contains("shelf_")
			or nlow.contains("fridge_")
			or nlow.contains("checkout")
			or nlow.contains("candybowl")
			or nlow.contains("cctv")
		)
		var is_grass: bool = (
			nlow.contains("smallgreenerymerged")
			or nlow.contains("grass")
			or nlow.contains("lawn_blade")
			or nlow.contains("flower")
			or nlow.contains("shrub")
		)
		var is_small_prop: bool = (
			nlow.contains("smallpropsmerged")
			or nlow.contains("shtender")
			or nlow.contains("icecream")
			or nlow.contains("vodomat")
			or nlow.contains("manhole")
			or nlow.contains("stormgrate")
			or nlow.contains("bin")
			or nlow.contains("bench")
			or nlow.contains("sign")
			or nlow.contains("bollard")
			or nlow.contains("curb")
			or nlow.contains("poster")
			or nlow.contains("decor")
		)

		var mesh: Mesh = mi.mesh
		if mesh != null:
			var surf_count: int = mesh.get_surface_count()
			var all_clear_glass: bool = surf_count > 0
			var has_clear_glass: bool = false
			var has_foliage_or_fence: bool = false
			var is_static_bay_handle: bool = false
			var has_transparent_mat: bool = false

			for s: int in range(surf_count):
				var orig_mat: Material = mi.get_active_material(s)
				if orig_mat == null:
					all_clear_glass = false
					continue
				var mname: String = orig_mat.resource_name.to_lower()
				if _is_clear_shop_glass(mname):
					has_clear_glass = true
					has_transparent_mat = true
				else:
					all_clear_glass = false
				if mname.contains("glass_frosted"):
					has_transparent_mat = true
				if bay_flag and mname.contains("v10_chrome"):
					is_static_bay_handle = true
				if _is_foliage_or_fence(mname):
					has_foliage_or_fence = true
				var mat_id: int = orig_mat.get_instance_id()
				var fixed_mat: Material
				if mat_cache.has(mat_id):
					fixed_mat = mat_cache[mat_id] as Material
				else:
					fixed_mat = _upgrade_material(orig_mat, mname, stats)
					mat_cache[mat_id] = fixed_mat
				if fixed_mat != orig_mat:
					mi.set_surface_override_material(s, fixed_mat)

			# Hide static chrome door handle on V10_Bay_* so our interactive door handle replaces it
			if bay_flag and is_static_bay_handle:
				mi.visible = false

			# Cut out ONLY the central door opening inside V10_Bay_* so open doors are 100% passable
			# while keeping all surrounding storefront display windows visibly glazed
			if bay_flag and has_clear_glass and mesh is ArrayMesh and not mi.has_meta("door_cut_done"):
				var cut_mesh: ArrayMesh = _cut_central_door_pane(mesh as ArrayMesh)
				if cut_mesh != null:
					mi.mesh = cut_mesh
					for s2: int in range(cut_mesh.get_surface_count()):
						var ov: Material = mi.get_surface_override_material(s2)
						if ov != null:
							cut_mesh.surface_set_material(s2, ov)
					stats["door_cutouts"] = int(stats["door_cutouts"]) + 1
				mi.set_meta("door_cut_done", true)

			if is_interior:
				mi.visibility_range_end = 40.0
				mi.visibility_range_end_margin = 4.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				stats["culled_interiors"] = int(stats["culled_interiors"]) + 1
			elif is_grass:
				mi.visibility_range_end = 45.0
				mi.visibility_range_end_margin = 5.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				stats["culled_grass"] = int(stats["culled_grass"]) + 1
			elif is_small_prop:
				mi.visibility_range_end = 75.0
				mi.visibility_range_end_margin = 6.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				stats["culled_small"] = int(stats["culled_small"]) + 1
			elif all_clear_glass or has_clear_glass:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif has_foliage_or_fence:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			else:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

			# Collect large opaque building volumes for Occlusion Culling
			if (
				not is_interior
				and not is_grass
				and not is_small_prop
				and not has_transparent_mat
				and not has_foliage_or_fence
				and not bay_flag
				and not nlow.contains("road")
				and not nlow.contains("asphalt")
				and not nlow.contains("ground")
				and not nlow.contains("terrain")
				and not nlow.contains("sidewalk")
				and not nlow.contains("tree")
				and not nlow.contains("car")
			):
				var local_aabb: AABB = mi.mesh.get_aabb()
				var world_aabb: AABB = mi.global_transform * local_aabb
				var sz: Vector3 = world_aabb.size
				var footprint: float = sz.x * sz.z
				if sz.y > 10.0 and footprint > 60.0 and footprint < 3500.0 and sz.x > 2.5 and sz.z > 2.5:
					var inset: float = 0.4
					var bmin: Vector3 = world_aabb.position + Vector3(inset, 0.2, inset)
					var bsize: Vector3 = sz - Vector3(inset * 2.0, inset + 0.2, inset * 2.0)
					if bsize.x > 1.2 and bsize.y > 6.0 and bsize.z > 1.2:
						occluder_boxes.append(AABB(bmin, bsize))

	for child: Node in node.get_children():
		_process_node(child, mat_cache, stats, bay_flag, occluder_boxes)

func _build_building_occluders(boxes: Array[AABB]) -> void:
	var old_occ: Node = get_node_or_null("DistrictBuildingsOccluder")
	if old_occ != null:
		old_occ.queue_free()
	if boxes.is_empty():
		return

	# Convert world AABBs into local space of self and pack into one ArrayOccluder3D
	var inv_xf: Transform3D = global_transform.affine_inverse()
	var verts: PackedVector3Array = PackedVector3Array()
	var indices: PackedInt32Array = PackedInt32Array()

	const BOX_TRIS: Array[int] = [
		0, 2, 1, 0, 3, 2, # bottom (-y)
		4, 5, 6, 4, 6, 7, # top (+y)
		0, 1, 5, 0, 5, 4, # front (-z)
		2, 3, 7, 2, 7, 6, # back (+z)
		0, 4, 7, 0, 7, 3, # left (-x)
		1, 2, 6, 1, 6, 5, # right (+x)
	]

	for aabb: AABB in boxes:
		var base_idx: int = verts.size()
		var p0: Vector3 = aabb.position
		var p1: Vector3 = aabb.position + aabb.size
		var corners: Array[Vector3] = [
			inv_xf * Vector3(p0.x, p0.y, p0.z),
			inv_xf * Vector3(p1.x, p0.y, p0.z),
			inv_xf * Vector3(p1.x, p0.y, p1.z),
			inv_xf * Vector3(p0.x, p0.y, p1.z),
			inv_xf * Vector3(p0.x, p1.y, p0.z),
			inv_xf * Vector3(p1.x, p1.y, p0.z),
			inv_xf * Vector3(p1.x, p1.y, p1.z),
			inv_xf * Vector3(p0.x, p1.y, p1.z),
		]
		for c: Vector3 in corners:
			verts.append(c)
		for ti: int in BOX_TRIS:
			indices.append(base_idx + ti)

	var arr_occ: ArrayOccluder3D = ArrayOccluder3D.new()
	arr_occ.set_arrays(verts, indices)
	var occ_node: OccluderInstance3D = OccluderInstance3D.new()
	occ_node.name = "DistrictBuildingsOccluder"
	occ_node.occluder = arr_occ
	add_child(occ_node)
	occluder_box_count = boxes.size()

func _cut_central_door_pane(src: ArrayMesh) -> ArrayMesh:
	var out_mesh: ArrayMesh = ArrayMesh.new()
	var any_cut: bool = false
	for s: int in range(src.get_surface_count()):
		var arrays: Array = src.surface_get_arrays(s)
		var mat: Material = src.surface_get_material(s)
		if arrays.size() <= Mesh.ARRAY_VERTEX:
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		if verts.is_empty():
			continue
		var has_idx: bool = arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null
		var indices: PackedInt32Array = PackedInt32Array()
		if has_idx:
			indices = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
		var tri_count: int = int(indices.size() / 3) if has_idx else int(verts.size() / 3)
		var kept_idx: PackedInt32Array = PackedInt32Array()
		for t: int in range(tri_count):
			var i0: int = indices[t * 3] if has_idx else (t * 3)
			var i1: int = indices[t * 3 + 1] if has_idx else (t * 3 + 1)
			var i2: int = indices[t * 3 + 2] if has_idx else (t * 3 + 2)
			var v0: Vector3 = verts[i0]
			var v1: Vector3 = verts[i1]
			var v2: Vector3 = verts[i2]
			var cx: float = (v0.x + v1.x + v2.x) / 3.0
			var cy: float = (v0.y + v1.y + v2.y) / 3.0
			if absf(cx) < 0.56 and cy < 2.26:
				any_cut = true
				continue
			kept_idx.append(i0)
			kept_idx.append(i1)
			kept_idx.append(i2)
		if kept_idx.is_empty():
			continue
		var new_arrays: Array = arrays.duplicate()
		new_arrays[Mesh.ARRAY_INDEX] = kept_idx
		out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arrays)
		if mat != null:
			out_mesh.surface_set_material(out_mesh.get_surface_count() - 1, mat)
	if not any_cut:
		return null
	return out_mesh

func _is_clear_shop_glass(mname: String) -> bool:
	return (
		mname.contains("v11_clearshopglass")
		or mname.contains("mat_shop_clearglass")
		or mname.contains("v9_glass_clear")
		or mname.contains("glass_clear")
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
		var glass: StandardMaterial3D = StandardMaterial3D.new()
		glass.resource_name = orig.resource_name
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.albedo_color = Color(0.68, 0.86, 0.96, 0.28)
		glass.roughness = 0.04
		glass.metallic = 0.14
		glass.metallic_specular = 0.95
		glass.clearcoat_enabled = true
		glass.clearcoat = 0.9
		glass.clearcoat_roughness = 0.04
		glass.cull_mode = BaseMaterial3D.CULL_DISABLED
		glass.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		stats["glass_mats"] = int(stats["glass_mats"]) + 1
		return glass

	var mat: BaseMaterial3D = orig.duplicate() as BaseMaterial3D

	if mname.contains("glass_frosted"):
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.78, 0.90, 0.98, 0.34)
		mat.roughness = 0.26
		mat.metallic = 0.10
		mat.clearcoat_enabled = true
		mat.clearcoat = 0.55
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		stats["glass_mats"] = int(stats["glass_mats"]) + 1
		return mat

	if _is_asphalt_road(mname):
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.22, 0.22, 0.22)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.roughness = clampf(mat.roughness, 0.78, 0.94)
		road_materials.append(mat)
		_base_road_roughness[mat.get_instance_id()] = mat.roughness
		stats["road_mats"] = int(stats["road_mats"]) + 1
		return mat

	if _is_sidewalk_paving(mname):
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.38, 0.38, 0.38)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.roughness = clampf(mat.roughness, 0.72, 0.92)
		road_materials.append(mat)
		_base_road_roughness[mat.get_instance_id()] = mat.roughness
		stats["road_mats"] = int(stats["road_mats"]) + 1
		return mat

	if mname.contains("mat_res_glass"):
		mat.roughness = 0.06
		mat.metallic = 0.35
		mat.clearcoat_enabled = true
		mat.clearcoat = 0.7
		return mat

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
		stats["emissive_mats"] = int(stats["emissive_mats"]) + 1
		return mat

	return mat
