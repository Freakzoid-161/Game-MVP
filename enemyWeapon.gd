extends Node3D
@onready var fire_rate: Timer = $FireRate
@onready var reaction: Timer = $Reaction
@onready var hurt_box: Area3D = $"../../../playerCharacter/Hurt_box"

@onready var trigger: Timer = $TriggerResist
var target_basis
var target_vector
@onready var head: Area3D = $"../../../playerCharacter/HeadDetection"
@onready var body: Area3D = $"../../../playerCharacter/BodyDetection"
@onready var firing_sfx: AudioStreamPlayer3D = $FiringSfx
@onready var trigger_sfx: AudioStreamPlayer3D = $TriggerSfx

@onready var player: CharacterBody3D = $"../../../playerCharacter"
@onready var controller: CharacterBody3D = $"../.."

@onready var shoot_check: RayCast3D = $RayCast3D
var firing = false
var seen = false
var damage = 10
const automatic = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target_vector = 0
	target_basis = basis
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if controller.inVision:
		target_vector = global_position.direction_to(hurt_box.global_position)
		target_basis = Basis.looking_at(-target_vector)
	global_basis = global_basis.slerp(target_basis, 0.05)
	
	if controller.current_state == 2 and !seen:
		seen = true
		attack()
		print("i see em")
		
		
func attack():
	reaction.start()


func _on_reaction_timeout() -> void:
	if controller.current_state == 2:
		trigger.start()
		firing = true
		$TriggerSfx.play()
	else:
		firing = false
		seen = false


func _on_trigger_resist_timeout() -> void:
	shoot()

func shoot():
	var target = shoot_check.get_collider()
	if target != null and target.is_in_group("Player"):
		target.Player_hit(damage)
		print(target)
	$FiringSfx.play()
	fire_rate.start()

func _on_fire_rate_timeout() -> void:
	if controller.current_state == 2 and automatic:
		shoot()
		firing = true
	elif controller.current_state == 2 and !automatic:
		trigger.start()
		firing = true
	else:
		firing = false
		seen = false
