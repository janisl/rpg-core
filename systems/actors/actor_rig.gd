class_name ActorRig
extends Node3D

enum UpperBodyAnimation {
	NEUTRAL,
	FISTS,
	PISTOL,
}

@export var idle_random_range := 1.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree

@onready var head_turn: LookAtModifier3D = $GeneralSkeleton/HeadTurn
@onready var look_pivot: Node3D = $LookPivot
@onready var look_target: Node3D = $LookPivot/LookTarget
@onready var head: Node3D = %Head
@onready var sight_indicator: DetectionIndicator = $HeadAttachment/SightIndicator
@onready var sight_detection_area: Area3D = $HeadAttachment/SightDetectionArea
@onready var hand_slot: Node3D = %HandSlot

@onready var physical_bone_simulator: PhysicalBoneSimulator3D = $GeneralSkeleton/PhysicalBoneSimulator
@onready var ragdoll_skeleton_modifier: RagdollSkeletonModifier = $GeneralSkeleton/RagdollSkeletonModifier
@onready var physical_bone_chest: PhysicalBone3D = $"GeneralSkeleton/PhysicalBoneSimulator/Physical Bone Chest"

var is_crouching: bool:
	set(value):
		is_crouching = value
		if is_crouching:
			_anim_tree_state.travel("Crouching")
		else:
			_anim_tree_state.travel("Standing")

var upper_body_animation: UpperBodyAnimation:
	set(value):
		upper_body_animation = value
		match upper_body_animation:
			UpperBodyAnimation.NEUTRAL:
				_upper_body_travel("Neutral", 0)
			UpperBodyAnimation.FISTS:
				_upper_body_travel("RaisedFists", 1)
			UpperBodyAnimation.PISTOL:
				_upper_body_travel("PistolReady", 1)

var _actor: Actor
var _ragdoll_interactions: Array[InteractionComponent]
var _anim_tree_state: AnimationNodeStateMachinePlayback
var _upper_body_blend: float


func _ready() -> void:
	add_to_group("persist_component")
	_actor = get_parent()

	for node in physical_bone_simulator.find_children("", "InteractionComponent"):
		_ragdoll_interactions.append(node)
		node.is_disabled = true

	animation_tree["parameters/LowerBody/Standing/BlendTree/TimeSeek/seek_request"] = randf_range(0.0, idle_random_range)
	animation_tree.process_mode = Node.PROCESS_MODE_INHERIT
	_anim_tree_state = animation_tree["parameters/LowerBody/playback"]


func _physics_process(delta: float) -> void:
	if physical_bone_simulator.active:
		return

	var relative_velocity := _actor.global_basis.inverse() * (_actor.velocity * Vector3(1, 0, 1))
	var rel_velocity_xz := Vector2(-relative_velocity.x, -relative_velocity.z)
	animation_tree["parameters/LowerBody/Standing/blend_position"] = rel_velocity_xz / 4
	animation_tree["parameters/LowerBody/Crouching/blend_position"] = rel_velocity_xz / 4

	var upper_blend:float = animation_tree["parameters/UpperBodyBlend/blend_amount"]
	animation_tree["parameters/UpperBodyBlend/blend_amount"] = move_toward(upper_blend, _upper_body_blend, delta * 4)


func save_state() -> Dictionary:
	var state := Dictionary()

	state[&"head_turn_active"] = head_turn.active
	state[&"head_turn_target"] = head_turn.target_node
	state[&"look_pivot_rotation"] = look_pivot.rotation

	state[&"is_crouching"] = is_crouching
	state[&"upper_body_animation"] = upper_body_animation

	state[&"is_ragdoll"] = physical_bone_simulator.active
	if physical_bone_simulator.active:
		state[&"ragdoll"] = ragdoll_skeleton_modifier.save_state()
		for interaction in _ragdoll_interactions:
			var path := get_path_to(interaction)
			state[path] = interaction.save_state()
	return state


func load_state(state: Dictionary) -> void:
	head_turn.active = state.get(&"head_turn_active", false)
	head_turn.target_node = state.get(&"head_turn_target", NodePath(""))
	look_pivot.rotation = state.get(&"look_pivot_rotation", Vector3.ZERO)

	is_crouching = state.get(&"is_crouching", false)
	upper_body_animation = state.get(&"upper_body_animation", UpperBodyAnimation.NEUTRAL)

	var is_ragdoll: bool = state.get(&"is_ragdoll", false)
	if is_ragdoll:
		ragdoll_skeleton_modifier.load_state(state.get(&"ragdoll", Dictionary()))
		for interaction in _ragdoll_interactions:
			var path := get_path_to(interaction)
			interaction.load_state(state.get(path, Dictionary()))


func set_mesh_layer(layer: int) -> void:
	var meshes := %GeneralSkeleton.find_children("*", "MeshInstance3D", true, false)
	for m in meshes:
		m.layers = layer


func play_attack() -> void:
	animation_tree.set("parameters/UpperBody/RaisedFists/attack/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func play_hurt() -> void:
	animation_tree.set("parameters/hurt/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func attach_to_hand(node: Node) -> void:
	hand_slot.add_child(node)


func set_ragdoll_state() -> void:
	animation_tree.process_mode = Node.PROCESS_MODE_DISABLED
	animation_player.stop()
	animation_player.process_mode = Node.PROCESS_MODE_DISABLED
	physical_bone_simulator.active = true
	physical_bone_simulator.physical_bones_start_simulation()
	for interaction in _ragdoll_interactions:
		interaction.is_disabled = false


func apply_force_to_ragdoll(hit_info: HitInfo) -> void:
	physical_bone_chest.apply_central_impulse(hit_info.direction * 50)


func _upper_body_travel(state: String, blend: float) -> void:
	var upper_body_state: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/UpperBody/playback")
	_upper_body_blend = blend
	if upper_body_state.get_current_node() != state:
		upper_body_state.travel(state)
