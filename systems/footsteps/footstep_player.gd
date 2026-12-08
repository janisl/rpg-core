class_name FootstepPlayer
extends AudioStreamPlayer3D

@export var generic_footstep_profile: AudioStreamRandomizer
@export var generic_landing_profile: AudioStreamRandomizer
@export var footstep_material_library: FootstepMaterialLibrary
@export var landing_material_library: FootstepMaterialLibrary

@export_group("Object noise generation")
@export var is_npc := false
@export var sound_reduction_divisor := 2.0
@export var footstep_noise_duration := 0.5

var _last_result: Dictionary
var _parent_rid: RID


func _ready() -> void:
	_parent_rid = get_parent().get_rid()


func play_footstep(volume: float, speed: float) -> void:
	_play_interaction(volume, 1.0, speed, footstep_material_library, generic_footstep_profile)


func play_landing(volume: float, pitch: float, speed: float) -> void:
	_play_interaction(volume, pitch, speed, landing_material_library, generic_landing_profile)


func _play_interaction(volume: float, pitch: float, speed: float, material_library: FootstepMaterialLibrary, fallback_profile: AudioStreamRandomizer) -> void:
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + Vector3(0, -1, 0))
	query.exclude = [ _parent_rid ]
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if not result:
		return
	_last_result = result

	if _play_by_footstep_surface(result.collider, volume, pitch, speed):
		return
	if _play_by_material(result.collider, material_library, volume, pitch, speed):
		return

	_play_sound(fallback_profile, volume, pitch)
	_spawn_footstep_noise(speed)


func _play_by_footstep_surface(collider : Node3D, volume: float, pitch: float, speed: float) -> bool:
	var footstep_surface_child: AudioStreamRandomizer = _get_footstep_surface_child(collider)
	if footstep_surface_child:
		_play_sound(footstep_surface_child, volume, pitch)
		_spawn_footstep_noise(speed)
		return true
	if collider is FootstepSurface and collider.footstep_profile:
		_play_sound(collider.footstep_profile, volume, pitch)
		_spawn_footstep_noise(speed)
		return true
	return false


func _get_footstep_surface_child(collider : Node3D) -> AudioStreamRandomizer:
	var footstep_surfaces := collider.find_children("", "FootstepSurface")
	if footstep_surfaces:
		return footstep_surfaces[0].footstep_profile
	return null


func _play_by_material(collider: Node3D, material_library: FootstepMaterialLibrary, volume: float, pitch: float, speed:float) -> bool:
	if not material_library:
		return false
	var material: Material = _get_surface_material(collider)
	if not material:
		return false
	var profile: AudioStreamRandomizer = material_library.get_footstep_profile_by_material(material)
	var sound_multiplier: float = material_library.get_sound_multiplier_by_material(material)
	if not profile:
		return false
	_play_sound(profile, volume, pitch)
	_spawn_footstep_noise(speed * sound_multiplier)
	return true


func _get_surface_material(collider: Node3D) -> Material:
	var mesh_instance: MeshInstance3D
	var meshes: Array = []
	if collider is CSGShape3D:
		if collider is CSGCombiner3D:
			if collider.material_override:
				return collider.material_override
			meshes = collider.get_meshes()
		else:
			return collider.material
	elif collider is StaticBody3D or collider is RigidBody3D:
		if collider.get_parent() is MeshInstance3D:
			mesh_instance = collider.get_parent()
		else:
			meshes = collider.find_children("", "MeshInstance3D")

	if meshes:
		for m: MeshInstance3D in meshes:
			var mat := _get_mesh_material(m)
			if mat:
				return mat

	if mesh_instance:
		return _get_mesh_material(mesh_instance)
	return null


func _get_mesh_material(mesh_instance: MeshInstance3D) -> Material:
	var mesh := mesh_instance.mesh
	if mesh.get_surface_count() == 0:
		return null
	if mesh.get_surface_count() == 1:
		return mesh.surface_get_material(0)
	var face: Variant = null

	var ray: Vector3 = _last_result['position'] - global_position
	var faces := mesh.get_faces()

	var aabb := mesh.get_aabb() as AABB
	var accuracy := roundf(4 * aabb.size.length_squared())
	var snap := aabb.size / accuracy

	var coord: Variant = null

	@warning_ignore("integer_division")
	for i in range(len(faces) / 3):
		var face_idx := i * 3
		var a := mesh_instance.to_global(faces[face_idx])
		var b := mesh_instance.to_global(faces[face_idx+1])
		var c := mesh_instance.to_global(faces[face_idx+2])
		var ray_t: Variant = Geometry3D.ray_intersects_triangle(global_position, ray, a, b, c)
		if ray_t:
			face = faces.slice(face_idx, face_idx + 3)
			coord = [round(faces[face_idx] / snap), round(faces[face_idx + 1] / snap),round(faces[face_idx + 2] / snap)]
			break
	var mat: Material = null
	if face:
		for surface in range(mesh.get_surface_count()):
			var surf: Array = mesh.surface_get_arrays(surface)[0]
			var has_vert_a := false
			var has_vert_b := false
			var has_vert_c := false
			for vert: Vector3 in surf:
				var vert_coord: Vector3 = round(vert / snap)
				has_vert_a = has_vert_a or vert_coord == coord[0]
				has_vert_b = has_vert_b or vert_coord == coord[1]
				has_vert_c = has_vert_c or vert_coord == coord[2]
				if has_vert_a and has_vert_b and has_vert_c:
					mat = mesh.surface_get_material(surface)
					break
			if has_vert_a and has_vert_b and has_vert_c:
				break
	return mat


func _play_sound(profile: AudioStreamRandomizer, volume: float, pitch: float) -> void:
	stream = profile
	volume_db = volume
	pitch_scale = pitch
	play()


func _spawn_footstep_noise(noise_size: float) -> void:
	if is_npc:
		return
	var noise: ObjectNoise = ObjectNoise.new()
	noise.set_parameters(ObjectNoise.NoiseType.Footstep, noise_size / sound_reduction_divisor, footstep_noise_duration)
	get_tree().current_scene.add_child(noise)
	noise.global_position = global_position
