class_name MeleeWeapon
extends HitScanWeapon


func _perform_attack(from: Vector3, fire_direction: Vector3) -> void:
	_play_attack_sound(from)
	var _direction_basis := Basis.looking_at(fire_direction)

	var did_hit := false
	for i in _weapon_data.melee_rays:
		var angle := -_weapon_data.melee_range / 2.0 + i * _weapon_data.melee_range / (_weapon_data.melee_rays - 1)
		var direction := fire_direction.rotated(_direction_basis.y, angle)

		if _cast_ray(from, direction):
			did_hit = true

	if did_hit:
		_spawn_noise()


func _has_ammo() -> bool:
	return true


func _consume_ammo() -> void:
	pass
