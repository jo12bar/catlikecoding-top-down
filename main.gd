extends Node


const GAME_SAVE_PATH := "user://game.save"
const GAME_SAVE_VERSION := 1
const KEY_GAME_SAVE_VERSION := "version"
const KEY_MAP_PATH := "map_path"
const KEY_PER_MAP_DATA := "per_map_data"

const MAP_PATH_PREFIX := "res://maps/"

## The current game's save data.
var game_save_data := {}


func _ready() -> void:
	# Load game save data if it exists.
	if FileAccess.file_exists(GAME_SAVE_PATH):
		var game_save_file := FileAccess.open(GAME_SAVE_PATH, FileAccess.READ)
		game_save_data = game_save_file.get_var() as Dictionary
		
		# Check game save data's version.
		if game_save_data[KEY_GAME_SAVE_VERSION] > GAME_SAVE_VERSION:
			printerr(
				"Tried to load unknown future save file format {}! (expected {} or less)"
					.format([
						game_save_data[KEY_GAME_SAVE_VERSION],
						GAME_SAVE_VERSION
					], "{}")
				)
			game_save_data = {}
		
	game_save_data[KEY_GAME_SAVE_VERSION] = GAME_SAVE_VERSION
	if not game_save_data.has(KEY_PER_MAP_DATA):
		game_save_data[KEY_PER_MAP_DATA] = {}


## Load the next [GameMap] in the chain.
func load_next_map() -> void:
	var split_path := (game_save_data[KEY_MAP_PATH] as String).split(".")
	var next_map_number := split_path[1].to_int() + 1
	split_path[1] = str(next_map_number).pad_zeros(3)
	var next_map_path := ".".join(split_path)
	
	if not ResourceLoader.exists(next_map_path):
		split_path[1] = "001"
		next_map_path = ".".join(split_path)
	
	load_map(next_map_path)


## Load the player's saved [GameMap].
##
## Only works if the player actually has valid save data. Use
## [method Main.can_continue] to check for valid save data before calling this
## method.
func load_continue_map() -> void:
	if not can_continue():
		printerr("Tried to continue without a save file!")
		return
	
	# Make sure the map path is valid.
	var map_path := game_save_data[KEY_MAP_PATH] as String
	if (
		not map_path.begins_with(MAP_PATH_PREFIX)
		or map_path.contains("..")
	):
		printerr('Invalid map path "{0}"!'.format([map_path]))
		return
	
	load_map(map_path)


## Load the [GameMap] scene given by the resource path [param map_path].
func load_map(map_path: String) -> void:
	ResourceLoader.load_threaded_request(map_path)
	
	get_tree().paused = true
	await MapTransition.play_exit_map()
	
	get_tree().change_scene_to_packed(
		ResourceLoader.load_threaded_get(map_path)
	)
	
	await MapTransition.play_enter_map()
	get_tree().paused = false


## To be called by [GameMap]'s after they've been loaded.
##
## [param map] should be the [GameMap] itself.
##
## This takes care of globally tracking the current map and updating save data.
## Will also set [member GameMap.map_save_data] based on the per-map save data
## stored in the save file (if it exists).
func map_loaded(map: GameMap) -> void:
	var map_path := map.scene_file_path
	game_save_data[KEY_MAP_PATH] = map_path
	
	var per_map_data := game_save_data[KEY_PER_MAP_DATA] as Dictionary
	if not per_map_data.has(map_path):
		per_map_data[map_path] = {}
	map.map_save_data = per_map_data[map_path]
	
	var game_save_file := FileAccess.open(GAME_SAVE_PATH, FileAccess.WRITE)
	game_save_file.store_var(game_save_data)


## Returns [code]true[/code] if there's an existing save game that the player
## can continue from. Otherwise, returns [code]false[/code].
func can_continue() -> bool:
	return game_save_data.has(KEY_MAP_PATH)
