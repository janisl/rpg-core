class_name ObjectNoise
extends Area3D

enum NoiseType {
	Impact,
	WeaponFire,
	Footstep,
}

var magnitude: float
var noise_duration: float
var noise_type: NoiseType

var collider: CollisionShape3D

func _ready() -> void:
	collider = CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = magnitude
	collider.shape = sphere
	collision_layer = 0
	set_collision_layer_value(PhysicsLayers.NOISE_DETECTION, true)
	add_child(collider)

	if DevTools.show_noise_objects:
		_spawn_debug_mesh()

	await get_tree().create_timer(noise_duration).timeout
	queue_free()


func set_parameters(_noise_type: NoiseType, _noise_size: float, _noise_duration: float) -> void:
	noise_type = _noise_type
	magnitude = _noise_size
	noise_duration = _noise_duration


func _spawn_debug_mesh() -> void:
	var debug_mesh := MeshInstance3D.new()
	debug_mesh.mesh = SphereMesh.new()
	debug_mesh.mesh.radius = magnitude
	debug_mesh.mesh.height = magnitude*2
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 0, 0, 0.5)
	debug_mesh.material_override = mat
	add_child(debug_mesh)
	var tween := create_tween()
	tween.tween_property(debug_mesh, "material_override:albedo_color", Color(1, 0, 0, 0), noise_duration)
