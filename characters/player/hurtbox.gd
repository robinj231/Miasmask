extends Area3D
@onready var player: CharacterBody3D = $".."

func _process(float):
	for i in get_overlapping_areas():
		if i.get_name() == "AttackHitbox":
			player.take_damage();
		if i.get_name() == "GasHitbox":
			player.take_gas_damage();
		if i.get_name() == "HPMachine":
			player.heal_machine(true)
		if i.get_name() == "O2Machine":
			player.heal_machine(false)
		if i.get_name() == "ArrowKeyTut" || "CtrlTut" || "AltTut":
			player.show_message(i.get_name());
