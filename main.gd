extends Node


const GAME_SAVE_PATH := "user://game.save"

## File path to the currently-loadedd Map.
var current_map_path: String


## Load the next map in the chain.
func load_next_map() -> void:
	var split_path := current_map_path.split(".")
	var next_map_number := split_path[1].to_int() + 1
	split_path[1] = str(next_map_number).pad_zeros(3)
	var next_map_path := ".".join(split_path)
	
	if not ResourceLoader.exists(next_map_path):
		split_path[1] = "001"
		next_map_path = ".".join(split_path)
	
	ResourceLoader.load_threaded_request(next_map_path)
	
	get_tree().paused = true
	await MapTransition.play_exit_map()
	
	get_tree().change_scene_to_packed(
		ResourceLoader.load_threaded_get(next_map_path)
	)
	
	await MapTransition.play_enter_map()
	get_tree().paused = false


## To be called by Map's after they've been loaded.
##
## [param map_path] should be the Map scene's own resource path.
##
## This takes care of globally tracking the current Map and updating save data.
func map_loaded(map_path: String) -> void:
	current_map_path = map_path
	
	var game_save_file := FileAccess.open(GAME_SAVE_PATH, FileAccess.WRITE)
	game_save_file.store_string(map_path)
