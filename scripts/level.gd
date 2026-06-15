extends Node2D

const FILL_PERCENTAGE_ROCKS := 0.25
const ROCK_SCENE := preload("res://scenes/rock.tscn")

@onready var rock_container: Node2D = $RockContainer
@onready var current_map: Node2D = $Map
@onready var player: Player = $Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_generate_rocks()
	_position_objects()


func _position_objects():
	var player_spawn:= current_map.get_node("PlayerSpawn")
	player.reset(player_spawn.position)

func _generate_rocks():
	for child in rock_container.get_children(): 
		child.queue_free() #removes existing old rocks
	
	var ground_layer:TileMapLayer = current_map.get_node("Ground")
	var props_layer:TileMapLayer = current_map.get_node("Props")
	var ground_cells_coordinates := ground_layer.get_used_cells()
	var available_cells := []
	
	for cell in ground_cells_coordinates:
		var tile_data = ground_layer.get_cell_tile_data(cell) #tile data for the specific coordinate
		
	#to check if theres props, also the get_cell_source_id returns -1 if cell is empty
		if props_layer.get_cell_source_id(cell) != -1:
			continue
			
		if tile_data and tile_data.get_custom_data("can_spawn_rocks") == true:
			available_cells.append(cell)
			
	available_cells.shuffle()
	
	var num_rocks := int(available_cells.size() * FILL_PERCENTAGE_ROCKS)
	
	for i in range(num_rocks):
		var cell = available_cells[i]
		var rock = ROCK_SCENE.instantiate()
		
		#getting local position from tilemap
		var local_pos = ground_layer.map_to_local(cell)
		rock.global_position = local_pos
		
		rock_container.add_child(rock)
	
		
