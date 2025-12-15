class_name TeleporterDestination
extends Area2D


## Emitted when the teleeporter switches between being invalid or valid.
signal validity_changed(valid: bool)


@export var sprite: AnimatedSprite2D
@export var particles: GPUParticles2D


## Count of objects currently in this teleporter.
var object_count := 0


func _on_body_entered(body: Node2D) -> void:
	var object := body as InteractiveObject
	if object:
		if object_count == 0:
			validity_changed.emit(false)
		object_count += 1


func _on_body_exited(body: Node2D) -> void:
	var object := body as InteractiveObject
	if object:
		object_count -= 1
		if object_count == 0:
			validity_changed.emit(true)
