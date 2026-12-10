extends GridContainer

var room_gen : RoomGeneration
var icons : Array[TextureRect]
var visited : Array[Room] = []

var room_texture : Texture = preload("res://Sprites/Items/minimap_room.tres")
var player_room_texture : Texture = preload("res://Sprites/Items/minimap_player_room.tres")

const COLOR_VISITED := Color(1, 1, 1, 1.0)
const COLOR_UNVISITED := Color(1, 1, 1, 0.3)   # salas sin explorar, atenuadas

func _ready():
	GlobalSignals.OnPlayerEnterRoom.connect(_on_player_enter_room)

func _on_player_enter_room(room : Room):
	if not room_gen:
		room_gen = get_node("/root/Main/RoomGeneration")
		for child in get_children():
			if child is TextureRect:
				icons.append(child)

	if not visited.has(room):
		visited.append(room)

	for x in range(room_gen.map_size):
		for y in range(room_gen.map_size):
			var r = room_gen.get_room_from_map(x, y)
			var i = x + y * room_gen.map_size
			if i >= len(icons):
				continue

			if not r:
				icons[i].texture = null
			elif r == room:
				icons[i].texture = player_room_texture
				icons[i].modulate = COLOR_VISITED
			elif visited.has(r):
				icons[i].texture = room_texture
				icons[i].modulate = COLOR_VISITED
			else:
				icons[i].texture = room_texture
				icons[i].modulate = COLOR_UNVISITED
