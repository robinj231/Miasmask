extends Node3D
@onready var gas_zombie: CharacterBody3D = $"../Enemies/GasZombie"
enum EnemyState {IDLE, PURSUE, ATTACK, DAMAGED, FALLEN}
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var ended = false;

func _process(delta):
	if gas_zombie.state == EnemyState.FALLEN && !ended:
		ended = true;
		animation_player.play("EndingAnim")
	if ended && !animation_player.is_playing():
		get_tree().change_scene_to_file("res://credits.tscn")
