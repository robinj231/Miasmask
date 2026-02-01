extends Area3D
@onready var zombie: CharacterBody3D = $".."

func take_damage():
	zombie.take_damage()
