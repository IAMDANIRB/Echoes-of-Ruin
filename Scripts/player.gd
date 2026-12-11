extends CharacterBody2D

@export var cur_hp : int = 8
@export var max_hp : int = 8

@export var move_speed : float = 50
var is_dead : bool = false

@export var shoot_rate : float = 0.4
var last_shoot_time : float
var projectile_scene : PackedScene = preload("res://Scenes/Projectiles/projectile.tscn")

@onready var sprite : Sprite2D = $Sprite
@onready var weapon_origin : Node2D = $Weapon
@onready var muzzle : Node2D = $Weapon/Muzzle

func _ready():
	cur_hp = PlayerData.cur_hp
	max_hp = PlayerData.max_hp
	move_speed = PlayerData.move_speed
	shoot_rate = PlayerData.shoot_rate
	GlobalSignals.OnPlayerUpdateHealth.emit.call_deferred(cur_hp, max_hp)

func _physics_process(delta):
	if is_dead:
		return
	var move_input : Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = move_input * move_speed
	move_and_slide()

func _process(delta):
	if is_dead:
		return
	var mouse_pos : Vector2 = get_global_mouse_position()
	var mouse_dir : Vector2 = (mouse_pos - global_position).normalized()
	weapon_origin.rotation_degrees = rad_to_deg(mouse_dir.angle()) + 90
	
	sprite.flip_h = mouse_dir.x < 0
	
	if Input.is_action_pressed("attack"):
		if Time.get_unix_time_from_system() - last_shoot_time > shoot_rate:
			_shoot()

func _shoot():
	last_shoot_time = Time.get_unix_time_from_system()
	
	var proj = projectile_scene.instantiate()
	get_tree().current_scene.add_child(proj)
	proj.global_position = muzzle.global_position
	proj.rotation = weapon_origin.rotation
	proj.owner_character = self
	
	$ShootSound.play()

func take_damage (amount : int):
	if is_dead:
		return
	cur_hp -= amount
	_shake()
	_damage_flash()
	GlobalSignals.OnPlayerUpdateHealth.emit(cur_hp, max_hp)
	$DamageSound.play()
	if cur_hp <= 0:
		die()
	

func _damage_flash():
	visible = false
	await get_tree().create_timer(0.07).timeout
	visible = true

func _shake(strength : float = 3.0):
	var cam = get_viewport().get_camera_2d()
	if cam == null:
		return
	var t = create_tween()
	for i in 4:
		t.tween_property(cam, "offset", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.04)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.04)

func die ():
	if is_dead:
		return
	is_dead = true
	visible = true                    # por si justo estaba en el parpadeo del daño
	velocity = Vector2.ZERO
	weapon_origin.visible = false
	Music.stop()

	var tween := create_tween().set_parallel(true)
	tween.tween_property(sprite, "modulate", Color(1, 0.2, 0.2, 0.0), 0.9)   # rojo y se desvanece
	tween.tween_property(sprite, "rotation", PI, 0.9)                        # da media vuelta
	tween.tween_property(sprite, "scale", sprite.scale * 0.2, 0.9)           # se encoge

	await tween.finished
	GlobalSignals.OnPlayerDied.emit()

func heal(amount: int):
	cur_hp += amount
	if cur_hp > max_hp:
		cur_hp = max_hp
	
	GlobalSignals.OnPlayerUpdateHealth.emit(cur_hp, max_hp)
	
func save_stats():
	PlayerData.cur_hp = cur_hp
	PlayerData.max_hp = max_hp
	PlayerData.move_speed = move_speed
	PlayerData.shoot_rate = shoot_rate
	
