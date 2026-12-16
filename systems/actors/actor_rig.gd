class_name ActorRig
extends Node3D

@onready var physical_bone_simulator: PhysicalBoneSimulator3D = $GeneralSkeleton/PhysicalBoneSimulator
@onready var ragdoll_skeleton_modifier: RagdollSkeletonModifier = $GeneralSkeleton/RagdollSkeletonModifier
@onready var physical_bone_chest: PhysicalBone3D = $"GeneralSkeleton/PhysicalBoneSimulator/Physical Bone Chest"

var _ragdoll_interactions: Array[InteractionComponent]


func _ready() -> void:
	add_to_group("persist_component")
	if not physical_bone_simulator:
		return
	for node in physical_bone_simulator.find_children("", "InteractionComponent"):
		_ragdoll_interactions.append(node)
		node.is_disabled = true


func save_state() -> Dictionary:
	var state := Dictionary()
	if not physical_bone_simulator:
		return state
	state[&"is_ragdoll"] = physical_bone_simulator.active
	if physical_bone_simulator.active:
		state[&"ragdoll"] = ragdoll_skeleton_modifier.save_state()
		for interaction in _ragdoll_interactions:
			var path := get_path_to(interaction)
			state[path] = interaction.save_state()
	return state


func load_state(state: Dictionary) -> void:
	if not physical_bone_simulator:
		return
	var is_ragdoll: bool = state.get(&"is_ragdoll", false)
	if is_ragdoll:
		ragdoll_skeleton_modifier.load_state(state.get(&"ragdoll", Dictionary()))
		for interaction in _ragdoll_interactions:
			var path := get_path_to(interaction)
			interaction.load_state(state.get(path, Dictionary()))


func set_ragdoll_state() -> void:
	physical_bone_simulator.active = true
	physical_bone_simulator.physical_bones_start_simulation()
	for interaction in _ragdoll_interactions:
		interaction.is_disabled = false


func apply_force_to_ragdoll(hit_info: HitInfo) -> void:
	physical_bone_chest.apply_central_impulse(hit_info.direction * 50)
