class_name GameMap
extends Node


## The name of this map, shown in the HUD.
@export var map_name = "Map"

var registered_detector_count := 0
var valid_detector_count := 0
var current_map_time := 0.0


func _ready() -> void:
	# Hook up all the detector signals and track how many of them there are
	for child_node in get_children():
		var detector = child_node as Detector
		if detector:
			registered_detector_count += 1
			detector.validity_changed.connect(_on_detector_validity_changed)
	
	# Tell the Main script that this map is loaded
	Main.map_loaded(self)
	HUD.show_map_info(self)


func _process(delta: float) -> void:
	current_map_time += delta
	HUD.show_map_time(current_map_time)


func _on_detector_validity_changed(valid: bool) -> void:
	if valid:
		valid_detector_count += 1
		if valid_detector_count == registered_detector_count:
			Main.load_next_map()
	else:
		valid_detector_count -= 1
