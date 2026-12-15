class_name Enemy
extends CharacterBody2D

@export var cur_hp : int = 4
@export var max_hp : int = 4
@export var move_speed : float = 20

@export var attack_damage : int = 1
@export var attack_range : float = 10
@export var attack_rate : float = 0.5
var last_attack_time : float

@onready var sprite : Sprite2D = $Sprite

var room : Room
var is_active : bool = false
var player : CharacterBody2D

var player_direction : Vector2
var player_distance : float

var flash_mat : ShaderMaterial

func _ready ():
	add_to_group("Enemies")
	player = get_tree().get_first_node_in_group("Player")
	GlobalSignals.OnPlayerEnterRoom.connect(_on_player_enter_room)
	_setup_flash()
	_aplicar_dificultad()

func initialize (in_room : Room):
	is_active = false
	room = in_room

func _aplicar_dificultad ():
	max_hp = roundi(max_hp * PlayerData.mult_vida())
	cur_hp = max_hp
	move_speed *= PlayerData.mult_velocidad()
	attack_damage += PlayerData.bonus_dano()

func _on_player_enter_room (player_room : Room):
	is_active = player_room == room

func _physics_process(delta):
	if not is_active or not player:
		return
	
	player_direction = global_position.direction_to(player.global_position)
	player_distance = global_position.distance_to(player.global_position)
	
	sprite.flip_h = player_direction.x < 0
	if player_distance < attack_range:
		_try_attack()
		return
	
	velocity = player_direction * move_speed
	move_and_slide()

func _try_attack():
	if Time.get_unix_time_from_system() - last_attack_time < attack_rate:
		return
	
	last_attack_time = Time.get_unix_time_from_system()
	
	player.take_damage(attack_damage)

func take_damage (amount : int):
	cur_hp -= amount
	
	_damage_flash()
	$DamageSound.play()
	
	if cur_hp <= 0:
		die()

func _setup_flash():
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
"""
	flash_mat = ShaderMaterial.new()
	flash_mat.shader = shader
	sprite.material = flash_mat

func _damage_flash():
	flash_mat.set_shader_parameter("flash", 1.0)
	var t = create_tween()
	t.tween_property(flash_mat, "shader_parameter/flash", 0.0, 0.12)

func die ():
	GlobalSignals.OnDefeatEnemy.emit(self)
	queue_free()
