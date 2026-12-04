class_name WeaponData
extends WieldableData

@export_group("General settings")
@export var weapon_range := 0.0
@export var damage := 0.0
@export_range(0, 100) var accuracy := 50
@export_range(0, 100) var aim_accuracy := 100
@export var fire_offset := Vector3(0.1, -0.05, -0.1)
@export var aim_fire_offset := Vector3(0.0, -0.05, -0.1)
@export var prepare_attack_time := 0.0
@export var fire_rate := 2.0
@export var is_automatic := false
@export var fire_noise_magnitude := 0.0

@export_group("Ammo & reload")
@export var ammo_types: Array[AmmoData]
@export var magazine_size := 0
@export var reload_time := 1.5

@export_group("Audio")
@export var attack_sound: AudioStream
@export var reload_sound: AudioStream

@export_group("Muzzle flash")
@export var light_color := Color(1.0, 0.8, 0.4)
@export var light_energy := 10.0
@export var light_duration := 0.05

@export_group("Hit scan")
@export var pellet_count := 1
@export var spread_angle := 0.0
@export var bullet_tracer_chance := 0.5
@export var decal_scene: PackedScene
@export var impact_scene: PackedScene

@export_group("Projectile")
@export var projectile_speed := 50.0
@export_file("*.tscn") var projectile_scene: String

@export_group("Melee")
@export var melee_rays := 3
@export_range(0, 90, 0.1, "radians_as_degrees") var melee_range := deg_to_rad(30.0)

@export_group("Recoil")
@export_range(0, 90, 0.1, "radians_as_degrees") var recoil_cam_pitch := deg_to_rad(1.0)
@export_range(0, 90, 0.1, "radians_as_degrees") var recoil_cam_yaw := deg_to_rad(0.25)
@export_range(0, 90, 0.1, "radians_as_degrees") var recoil_cam_roll := 0.0
@export var recoil_model_kickback := 0.02
@export_range(0, 90, 0.1, "radians_as_degrees") var recoil_model_rise := deg_to_rad(8.0)
