class_name ActorRig
extends Node3D

@onready var physical_bone_simulator: PhysicalBoneSimulator3D = $GeneralSkeleton/PhysicalBoneSimulator
@onready var ragdoll_skeleton_modifier: RagdollSkeletonModifier = $GeneralSkeleton/RagdollSkeletonModifier

var _ragdoll_interactions: Array[InteractionComponent]


func _ready() -> void:
	add_to_group("persist_component")
	if not physical_bone_simulator:
		return
	for node in physical_bone_simulator.find_children("", "InteractionComponent"):
		_ragdoll_interactions.append(node)


func save_state() -> Dictionary:
	var state := Dictionary()
	state[&"is_ragdoll"] = physical_bone_simulator.active
	if physical_bone_simulator.active:
		state[&"ragdoll"] = ragdoll_skeleton_modifier.save_state()
		for interaction in _ragdoll_interactions:
			var path := get_path_to(interaction)
			state[path] = interaction.save_state()
	return state


func load_state(state: Dictionary) -> void:
	var is_ragdoll: bool = state.get(&"is_ragdoll", false)
	if is_ragdoll:
		ragdoll_skeleton_modifier.load_state(state.get(&"ragdoll", Dictionary()))
		for interaction in _ragdoll_interactions:
			var path := get_path_to(interaction)
			interaction.load_state(state.get(path, Dictionary()))
