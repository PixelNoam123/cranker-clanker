extends Node

enum Type {
	SPIKE,
	SMALL_SPIKE
}

const SCENES: Dictionary = {
	Type.SPIKE: preload("res://spike_hazard.tscn"),
	Type.SMALL_SPIKE: preload("res://small_spike_hazard.tscn")
}

@export var spawn_container: Node2D

func spawn(hazard_type: Type, pos: Vector2, rot_degrees: float = 0.0, initial_velocity: Vector2 = Vector2.ZERO) -> SpikeHazard:
	var scene: PackedScene = SCENES.get(hazard_type)
	if not scene:
		return null

	var hazard: SpikeHazard = scene.instantiate()
	hazard.global_position = pos
	hazard.rotation_degrees = rot_degrees
	hazard.velocity = initial_velocity

	var parent: Node = spawn_container if spawn_container else get_parent()
	parent.add_child(hazard)
	return hazard
