class_name ProjectileWeapon
extends Weapon


func _perform_attack(from: Vector3, fire_direction: Vector3) -> void:
	EffectsManager.spawn_light_flash(from, _weapon_data.light_color, _weapon_data.light_energy, _weapon_data.light_duration)
	_play_attack_sound(from)
	_spawn_noise()

	var projectile_scene := _get_projectile_scene()
	assert(projectile_scene, "No projectile assigned")

	var projectile := projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)

	projectile.global_position = from

	var accuracy_spread := _get_accuracy_spread()
	var direction := fire_direction + _get_spread_delta(fire_direction, accuracy_spread)

	var velocity := direction * _weapon_data.projectile_speed

	projectile.look_at(projectile.global_position + direction, Vector3.UP)
	projectile.get_node("ProjectileController").setup(_item_owner, velocity, _get_damage())
