extends SkeletonModifier3D
class_name RagdollSkeletonModifier

var _skeleton: Skeleton3D
var _physical_bone_simulator: PhysicalBoneSimulator3D
var _physical_bones: Array
var _bones_poses: Dictionary
var _bones_poses_updated_data: Dictionary
var _is_bones_poses_loaded: bool = false


func _ready() -> void:
	_skeleton = get_skeleton()
	if not _skeleton:
		return

	_skeleton.skeleton_updated.connect(_on_skeleton_ragdoll_skeleton_updated)

	var physical_bone_simulator_3ds: Array[Node] = _skeleton.find_children("", "PhysicalBoneSimulator3D")
	if len(physical_bone_simulator_3ds):
		_physical_bone_simulator = physical_bone_simulator_3ds[0]


func _process_modification_with_delta(_delta: float) -> void:
	if not _skeleton:
		return

	if not _is_bones_poses_loaded:
		return

	_is_bones_poses_loaded = false

	if not _bones_poses:
		return

	_physical_bone_simulator.physical_bones_stop_simulation()
	_physical_bone_simulator.active = false

	for index: int in _bones_poses.keys():
		_skeleton.set_bone_global_pose(index, _bones_poses[index])

	_physical_bone_simulator.active = true
	_physical_bone_simulator.physical_bones_start_simulation()

	var bone_map := {}

	for bone in _physical_bone_simulator.get_children():
		if bone is PhysicalBone3D:
			bone_map[bone.name] = bone

	for data: Dictionary in _physical_bones:
		var bone: PhysicalBone3D = bone_map.get(data[&"bone_name"])
		if bone:
			bone.transform = data[&"transform"]
			bone.linear_velocity = data[&"linear_velocity"]
			bone.angular_velocity = data[&"angular_velocity"]
			bone.can_sleep = data[&"can_sleep"]


func save_state() -> Dictionary:
	var state := Dictionary()
	_create_snapshot()
	
	state[&"physical_bones"] = _physical_bones
	state[&"bones_poses"] = _bones_poses
	return state


func load_state(state: Dictionary) -> void:
	_physical_bones = state.get(&"physical_bones", Array())
	_bones_poses = state.get(&"bones_poses", Dictionary())

	active = true
	_is_bones_poses_loaded = true


func _create_snapshot() -> void:
	_physical_bones = []

	for bone in _physical_bone_simulator.get_children():
		if bone is PhysicalBone3D:
			_physical_bones.append({
				&"bone_name": bone.name,
				&"transform": bone.transform,
				&"linear_velocity": bone.linear_velocity,
				&"angular_velocity": bone.angular_velocity,
				&"can_sleep": bone.can_sleep,
			})

	_bones_poses = _bones_poses_updated_data


func _on_skeleton_ragdoll_skeleton_updated() -> void:
	if not _skeleton:
		return

	for index in _skeleton.get_bone_count():
		_bones_poses_updated_data[index] = _skeleton.get_bone_global_pose(index)
