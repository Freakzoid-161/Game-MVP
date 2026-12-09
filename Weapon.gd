extends Node3D

@onready var shoot_check: RayCast3D = $"."
@onready var trigger_resist: Timer = $TriggerResist
@onready var fire_rate: Timer = $FireRate
@onready var crosshair: Sprite3D = $Crosshair


enum attack {off, on, fire}
var attack_state: attack = attack.off

var canFire = true
var firing = false
var trigger_state = 0.0
var fired = false
var damage = 25
var trigger_pulled
var target
var automatic = false
var ray_end
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
func _physics_process(delta: float) -> void:
	if shoot_check.is_colliding():
		ray_end = shoot_check.get_collision_point()
		crosshair.global_position = ray_end
func _on_controller_shoot(press) -> void:
	if press:
		trigger_pulled = true
		trigger_pull(true)
	elif !press:
		trigger_pulled = false
		trigger_pull(false)

# Called every frame. 'delta' is the elapsed time since the previous frame.

	
func trigger_pull(proceed):
	if proceed and !firing and canFire:
		firing = true
		trigger_resist.start()
		print("pressed")
		$TriggerSfx.play()
	elif !proceed and firing:
		firing = false
		trigger_resist.stop()
		print("let go")

func _on_trigger_resist_timeout() -> void:
	shoot()

func shoot():
	$FiringSfx.play()
	attack_state = attack.fire
	target = shoot_check.get_collider()
	if target != null:
		print(target)
		if target.is_in_group("Enemy"):
			target.Enemy_hit(damage)
	fire_rate.start()
	canFire = false
	fired = true


func _on_fire_rate_timeout() -> void:
	print("you can shoot again")
	canFire = true
	if trigger_pulled and automatic:
		shoot()
