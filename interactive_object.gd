class_name InteractiveObject
extends CharacterBody2D
## Generic superclass for any movable game object that can be interacted with.


## A reference to the interactive objecct's collision shape.
@export var collision_shape: CollisionShape2D


## Displace the object's current position by some [param offset].
func displace(offset: Vector2) -> void:
	position += offset


## Get's the bounding box for this object's collision shape in world coordinates.
## Technically inaccurate if the object is scaled or rotated, but should be
## good enough for this game.
func get_current_rect() -> Rect2:
	var rect := collision_shape.shape.get_rect()
	rect.position += position
	return rect
