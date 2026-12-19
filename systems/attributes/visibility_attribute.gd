class_name VisibilityAttribute
extends BaseAttribute

const NUM_DIRECTIONAL_RAY_CASTS = 3

@export_flags_3d_physics var ray_cast_collision_mask: int = PhysicsLayers.WORLD_MASK | PhysicsLayers.DYNAMIC_OBJECTS_MASK

var _counter: int


func _ready() -> void:
	super()
	remove_from_group("persist_component")


func _physics_process(_delta: float) -> void:
	_counter -= 1
	if _counter <= 0:
		_recalculate_value()
		_counter = 6


func _recalculate_value() -> void:
	value = clampf(_calculate_illumination() * max_value, 0, max_value)


func _calculate_illumination() -> float:
	var parent_position: Vector3 = get_parent().global_position
	var vertical_bounds: Vector2 = get_parent().get_body_vertical_bounds()
	var illumination := 0.0
	if get_tree().current_scene is Level:
		illumination += get_tree().current_scene.ambient_illumination
	for light in get_tree().current_scene.find_children("", "Light3D"):
		if not light.visible:
			continue
		if light is OmniLight3D:
			illumination += _calculate_omni_illumination(light, parent_position, vertical_bounds)
		elif light is SpotLight3D:
			illumination += _calculate_spot_illumination(light, parent_position, vertical_bounds)
		elif light is DirectionalLight3D:
			illumination += _calculate_directional_illumination(light, parent_position, vertical_bounds)
		elif light is AreaLight3D:
			illumination += _calculate_area_illumination(light, parent_position, vertical_bounds)
	return illumination


func _calculate_omni_illumination(light: OmniLight3D, parent_position: Vector3, vertical_bounds: Vector2) -> float:
	var light_position := light.global_position
	var closest_point := parent_position
	if light_position.y >= vertical_bounds.y:
		closest_point.y = vertical_bounds.y
	elif light_position.y <= vertical_bounds.x:
		closest_point.y = vertical_bounds.x
	else:
		closest_point.y = light_position.y

	var distance := light_position.distance_to(closest_point)
	if distance >= light.omni_range:
		return 0.0

	if light.shadow_enabled and not _cast_ray(light, light_position, closest_point):
		return 0.0

	var fraction := 1.0 - distance / light.omni_range
	return fraction * fraction * light.light_energy


func _calculate_spot_illumination(light: SpotLight3D, parent_position: Vector3, vertical_bounds: Vector2) -> float:
	var light_position := light.global_position
	var closest_point := parent_position
	if light_position.y >= vertical_bounds.y:
		closest_point.y = vertical_bounds.y
	elif light_position.y <= vertical_bounds.x:
		closest_point.y = vertical_bounds.x
	else:
		closest_point.y = light_position.y

	var distance := light_position.distance_to(closest_point)
	if distance >= light.spot_range:
		return 0.0

	var angle := (-light.global_basis.z).angle_to(closest_point - light.global_position)
	if angle >= deg_to_rad(light.spot_angle):
		return 0.0

	if light.shadow_enabled and not _cast_ray(light, light_position, closest_point):
		return 0.0

	var fraction := 1.0 - distance / light.spot_range
	return fraction * fraction * light.light_energy


func _calculate_directional_illumination(light: DirectionalLight3D, parent_position: Vector3, vertical_bounds: Vector2) -> float:
	for i in NUM_DIRECTIONAL_RAY_CASTS:
		var test_point := parent_position
		var fraction := float(i) / float(NUM_DIRECTIONAL_RAY_CASTS - 1)
		test_point.y = lerpf(vertical_bounds.x, vertical_bounds.y, fraction)

		if _cast_ray(light, test_point + light.global_basis.z * 100.0, test_point):
			return light.light_energy
	return 0


func _calculate_area_illumination(light: AreaLight3D, parent_position: Vector3, vertical_bounds: Vector2) -> float:
	var light_position := light.global_position
	var closest_point := parent_position
	if light_position.y >= vertical_bounds.y:
		closest_point.y = vertical_bounds.y
	elif light_position.y <= vertical_bounds.x:
		closest_point.y = vertical_bounds.x
	else:
		closest_point.y = light_position.y

	var distance := light_position.distance_to(closest_point)
	if distance >= light.area_range:
		return 0.0

	var dot := light.global_basis.z.dot(closest_point - light_position)
	if dot > 0:
		return 0.0

	var fraction := 1.0 - distance / light.area_range
	return fraction * fraction * light.light_energy


func _cast_ray(light: Light3D, from: Vector3, to: Vector3) -> bool:
	var space_state := light.get_world_3d().direct_space_state

	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = ray_cast_collision_mask
	var result := space_state.intersect_ray(query)

	return not result
