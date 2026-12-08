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

	_play_sound(fallback_profile, volume, pitch)
	_spawn_footstep_noise(speed)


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
