class_name Room
extends StaticBody2D

enum Direction
{
	NORTH,
	SOUTH,
	EAST,
	WEST
}

@export var doors_always_open : bool = false

@onready var entrance_north : RoomEntrance = $Entrance_North
@onready var entrance_south : RoomEntrance = $Entrance_South
@onready var entrance_east : RoomEntrance = $Entrance_East
@onready var entrance_west : RoomEntrance = $Entrance_West

var enemies_in_room : int

const COLOR_PARED := {
	1: Color(1.0, 1.0, 1.0),     # original
	2: Color(0.6, 0.8, 1.0),     # azul frío
	3: Color(1.0, 0.55, 0.5),    # rojizo
}

const COLOR_PUERTA := {
	1: Color(1.0, 1.0, 1.0),
	2: Color(0.4, 1.0, 0.9),     # turquesa
	3: Color(1.0, 0.85, 0.3),    # dorado
}

func _colorear_segun_nivel():
	var c_pared : Color = COLOR_PARED.get(PlayerData.nivel, Color.WHITE)
	var c_puerta : Color = COLOR_PUERTA.get(PlayerData.nivel, Color.WHITE)

	var base := get_node_or_null("Base")
	if base:
		base.modulate = c_pared

	for e in [entrance_north, entrance_south, entrance_east, entrance_west]:
		e.barrier.modulate = c_pared   # el muro que tapa las salidas sin sala
		e.door.modulate = c_puerta

func _ready ():
	GlobalSignals.OnDefeatEnemy.connect(_on_enemy_defeated)
	_colorear_segun_nivel()
	
	for child in get_children():
		if child is Enemy:
			enemies_in_room += 1
			child.initialize(self)

func initialize ():
	pass

func set_neighbor (neighbor_direction : Direction, neighbor_room : Room):
	if neighbor_direction == Direction.NORTH:
		entrance_north.set_neighbor(neighbor_room)
	elif neighbor_direction == Direction.SOUTH:
		entrance_south.set_neighbor(neighbor_room)
	elif neighbor_direction == Direction.EAST:
		entrance_east.set_neighbor(neighbor_room)
	elif neighbor_direction == Direction.WEST:
		entrance_west.set_neighbor(neighbor_room)

func player_enter (entry_direction : Direction, player : CharacterBody2D, first_room : bool = false):
	if entry_direction == Direction.NORTH:
		player.global_position = entrance_north.player_spawn.global_position
	elif entry_direction == Direction.SOUTH:
		player.global_position = entrance_south.player_spawn.global_position
	elif entry_direction == Direction.EAST:
		player.global_position = entrance_east.player_spawn.global_position
	elif entry_direction == Direction.WEST:
		player.global_position = entrance_west.player_spawn.global_position
	
	if first_room:
		player.global_position = global_position
	
	GlobalSignals.OnPlayerEnterRoom.emit(self)
	
	if enemies_in_room > 0 and not doors_always_open:
		close_doors()
	else:
		open_doors()

func _on_defeat_enemy (enemy):
	pass

func open_doors ():
	entrance_north.open_door.call_deferred()
	entrance_south.open_door.call_deferred()
	entrance_east.open_door.call_deferred()
	entrance_west.open_door.call_deferred()

func close_doors ():
	entrance_north.close_door.call_deferred()
	entrance_south.close_door.call_deferred()
	entrance_east.close_door.call_deferred()
	entrance_west.close_door.call_deferred()

func _on_enemy_defeated(enemy: Enemy):
	if enemy.get_parent() == self:
		enemies_in_room -= 1
		
	if enemies_in_room <= 0:
		open_doors()
