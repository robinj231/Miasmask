extends CharacterBody3D

@onready var camera_3d: Camera3D = $Camera3D
@onready var animation_player: AnimationPlayer = $HeadBobAnimationPlayer
@onready var weapon_animation_player: AnimationPlayer = $Camera3D/Items/WeaponAnimationPlayer
@onready var gas_mask_animation_player: AnimationPlayer = $Camera3D/Items/GasMaskAnimationPlayer
@onready var gas_mask_animation_tree = $Camera3D/Items/GasMaskAnimationTree.get("parameters/playback")
@onready var gun_cast: RayCast3D = $GunCast
@onready var gas_damage_timer: Timer = $GasDamageTimer
@onready var damage_voice: AudioStreamPlayer3D = $DamageVoice

@onready var health_bar: ProgressBar = $GUI/HealthBar
@onready var o_2_bar: ProgressBar = $GUI/O2Bar
@onready var arrow_key_label: Label = $GUI/ArrowKeyLabel
@onready var ctrl_label: Label = $GUI/CtrlLabel
@onready var alt_label: Label = $GUI/AltLabel
@onready var space_label: Label = $GUI/SpaceLabel
@onready var heal_sound: AudioStreamPlayer3D = $HealSound
@onready var gas_mask_sound: AudioStreamPlayer3D = $"Camera3D/Items/Gas Mask/GasMaskSound"


@export var move_speed: float = 3.0;
@export var turn_speed: float = 2.0;
@export var gravity: float = 30.0;

@export var max_health = 100;
@onready var cur_health = max_health;

@export var max_oxygen = 100;
@onready var cur_oxygen = max_oxygen;
@export var oxygen_decrease_rate = 2.5;

var dead = false;
@export var damaged = false;

var input_move_dir: float = 0.0;
var input_turn_dir: float = 0.0;

@export var mask_on = false;

func _process(delta):
	if mask_on:
		if(!gas_mask_sound.playing):
			gas_mask_sound.play()
	if !mask_on:
		if(gas_mask_sound.playing):
			gas_mask_sound.stop()
	arrow_key_label.visible = false;
	ctrl_label.visible = false;
	alt_label.visible = false;
	space_label.visible = false;
	cur_health = clamp(cur_health, 0, max_health);
	cur_oxygen = clamp(cur_oxygen, 0, max_oxygen);
	health_bar.value = cur_health;
	o_2_bar.value = cur_oxygen;
	if !dead && cur_health <= 0:
			dead = true;
			animation_player.play("Dead")
	if dead:
		if !animation_player.is_playing():
			get_tree().reload_current_scene();
	if Input.is_action_just_pressed("shoot_gun"):
		shoot_gun()
	if Input.is_action_just_pressed("quit"):
		get_tree().quit();
	#if Input.is_action_just_pressed("restart"):
		#get_tree().reload_current_scene();
	if Input.is_action_just_pressed("fullscreen"):
		var fs = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN;
		if fs:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED);
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN);
			
	if dead:
		return;
		
	input_move_dir = Input.get_axis("move_forward", "move_backward");
	input_turn_dir = Input.get_axis("turn_left", "turn_right");
	
	if !damaged:
		if(velocity.length() > 0.0):
			animation_player.play("head_bob");
		else:
			animation_player.play("head_rest");
			
	if Input.is_action_pressed("use_mask"):
		gas_mask_animation_tree.travel("GaskMaskOn")
	else:
		gas_mask_animation_tree.travel("GaskMaskOff")
		
	take_oxygen(delta)
	
func _physics_process(delta: float) -> void:
	if !damaged || dead:
		rotate_y(-input_turn_dir * turn_speed * delta);
	
		if input_move_dir > 0:
			velocity = transform.basis.z * input_move_dir * move_speed/4;
		else:
			velocity = transform.basis.z * input_move_dir * move_speed;
	else:
		velocity = Vector3.ZERO;
	
	if not is_on_floor():
		velocity.y -= gravity;
	move_and_slide();
	
func shoot_gun():
	if !damaged:
		if(!weapon_animation_player.is_playing()):
			weapon_animation_player.play("PistolShoot")
			if gun_cast.is_colliding():
				print(gun_cast.get_collider().get_name())
				if gun_cast.get_collider().get_name() == "ZombieHurtbox":
					gun_cast.get_collider().take_damage()
			
func take_damage():
	if !damaged:
		damaged = true;
		cur_health -= 15;
		if cur_health <= 0:
			dead = true;
			animation_player.play("Dead")
		else:
			animation_player.play("damaged")

func take_gas_damage():
	if !mask_on || cur_oxygen <= 0:
		if gas_damage_timer.is_stopped():
			damage_voice.play()
			cur_health -= 10;
			gas_damage_timer.start()
	
func take_oxygen(delta: float):
	if mask_on:
		cur_oxygen -= oxygen_decrease_rate * delta

func heal_machine(hpmachine: bool):
	space_label.visible = true;
	if hpmachine:
		if Input.is_action_just_pressed("use_machine"):
			cur_health = max_health;
			heal_sound.play()
	else:
		if Input.is_action_just_pressed("use_machine"):
			cur_oxygen = max_oxygen;
			heal_sound.play()

func show_message(name: String):
	if name == "ArrowKeyTut":
		arrow_key_label.visible = true;
	elif name == "CtrlTut":
		ctrl_label.visible = true;
	elif name == "AltTut":
		alt_label.visible = true;
