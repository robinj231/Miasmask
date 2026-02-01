extends CharacterBody3D

enum EnemyState {IDLE, PURSUE, ATTACK, DAMAGED, FALLEN}

var state: EnemyState = EnemyState.IDLE;

const GAS_VOLUME_ZOMBIE_ATTACK = preload("uid://bvwdii3ianilx")


@onready var detection_area: Area3D = $DetectionArea
@onready var attack_area: Area3D = $AttackArea
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var zombie_voice: AudioStreamPlayer3D = $ZombieVoice
@onready var blood_effect: GPUParticles3D = $Zombie/Skeleton3D/BoneAttachment3D/BloodEffect
@onready var gas_emission_sound: AudioStreamPlayer3D = $GasEmissionSound

@export var move_speed: float = 3.0;
@export var turn_speed: float = 2.0;
@export var gravity: float = 30.0;

@export var max_health = 100;
@onready var cur_health = max_health;

const ZOMBIE_19 = preload("uid://bainoforboojb")

var targetPos = Vector3.ZERO;

var move_dir = Vector3.ZERO;

var look_dir = Vector3.ZERO;

func _ready():
	if name == "GasZombie":
		max_health = 200;
	else:
		max_health = randi_range(80, 120)
	cur_health = max_health;
	animation_player.play("Idle");

func _process(delta: float):
	changeState();

func _physics_process(delta: float) -> void:
	stateMovement();
	
	if state != EnemyState.FALLEN:
		if not is_on_floor():
			velocity.y -= gravity;
		move_and_slide();
	
func stateMovement() -> void:
	match state:
		EnemyState.IDLE:
			velocity = Vector3.ZERO;
		EnemyState.PURSUE:
			move_dir = (targetPos - global_position).normalized()
			velocity = move_dir * move_speed;
			look_at(targetPos, Vector3.UP)
		EnemyState.ATTACK:
			velocity = Vector3.ZERO;
		EnemyState.FALLEN:
			velocity = Vector3.ZERO;
		EnemyState.DAMAGED:
			velocity = Vector3.ZERO;

func changeState() -> void:
	match state:
		EnemyState.IDLE:
			if cur_health <= 0:
				state = EnemyState.FALLEN;
				animation_player.play("Die");
				return
			if detection_area.has_overlapping_bodies():
				for i in detection_area.get_overlapping_bodies():
					if i.get_name() == "Player":
						state = EnemyState.PURSUE
						zombie_voice.stream = ZOMBIE_19;
						zombie_voice.play()
						animation_player.play("Run")
						targetPos = i.global_position;
			return;
		EnemyState.PURSUE:
			if cur_health <= 0:
				state = EnemyState.FALLEN;
				animation_player.play("Die");
				return
			var player_in_detection_area = false;
			if detection_area.has_overlapping_bodies():
				for i in detection_area.get_overlapping_bodies():
					if i.get_name() == "Player":
						player_in_detection_area = true;
						targetPos = i.global_position;
					if player_in_detection_area == true:
						if attack_area.has_overlapping_bodies():
							for j in attack_area.get_overlapping_bodies():
								if j.get_name() == "Player":
									state = EnemyState.ATTACK;
									animation_player.play("Attack");
			
			if !player_in_detection_area:
					state = EnemyState.IDLE;
					animation_player.play("Idle")
			return;
		EnemyState.ATTACK:
			if cur_health <= 0:
				state = EnemyState.FALLEN;
				animation_player.play("Die");
				return
			if(!animation_player.is_playing()):
				if name == "GasZombie":
					var gas_attack = GAS_VOLUME_ZOMBIE_ATTACK.instantiate();
					$"..".add_child(gas_attack)
					gas_attack.global_position = Vector3(global_position.x, global_position.y+2.441, global_position.z)
					gas_emission_sound.play()
				state = EnemyState.IDLE;
				animation_player.play("Idle")
		EnemyState.FALLEN:
			return
		EnemyState.DAMAGED:
			if cur_health <= 0:
				state = EnemyState.FALLEN;
				animation_player.play("Die");
				return
			if(!animation_player.is_playing()):
				state = EnemyState.IDLE;
				animation_player.play("Idle")

func take_damage():
	if state == EnemyState.FALLEN:
		return
	if state != EnemyState.ATTACK:
		state = EnemyState.DAMAGED
		animation_player.play("Damage");
	if(blood_effect.emitting):
		blood_effect.restart()
	else:
		blood_effect.emitting = true;
	cur_health -= 15;
