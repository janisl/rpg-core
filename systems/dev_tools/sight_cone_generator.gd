@tool
extends Area3D

@export_tool_button("Generate Sight Cone") var button := _generate_sight_range_collider
@export var sight_range_cone := Vector3(10, 10, 15)

@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D


func _generate_sight_range_collider() -> void:
	var sight_cone := ConvexPolygonShape3D.new()
	var points: PackedVector3Array
	points.append(Vector3(0, 0, 0))
	points.append(Vector3(-sight_range_cone.x, sight_range_cone.y, sight_range_cone.z))
	points.append(Vector3(sight_range_cone.x, sight_range_cone.y, sight_range_cone.z))
	points.append(Vector3(sight_range_cone.x, -sight_range_cone.y, sight_range_cone.z))
	points.append(Vector3(-sight_range_cone.x, -sight_range_cone.y, sight_range_cone.z))
	sight_cone.points = points
	collision_shape_3d.shape = sight_cone
