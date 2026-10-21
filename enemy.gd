extends CharacterBody3D


@export var player: CharacterBody3D
@export var see_check_1: RayCast3D
@export var see_check_2: RayCast3D
@export var detection_area: Area3D
@export var StandingTarget: Area3D
@export var CrouchedTarget: Area3D

signal seen

var in_sight_range: bool = false


enum state {OBLIVIOUS ,SUSPICIOUS ,COMBAT}
var current_state: state = state.OBLIVIOUS
var inVision: bool = false
var awareness =  0 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var checkHit = see_check_1.get_collider()
	var checkHit2 = see_check_2.get_collider()
	print (current_state)
	
	if awareness <= 15:
		current_state = state.OBLIVIOUS
	elif awareness >= 15 and awareness < 50:
		current_state = state.SUSPICIOUS
	elif awareness >= 50:
		current_state = state.COMBAT
	
	if !inVision and awareness >= 15:
		awareness -= 0.1
	elif !inVision and awareness <= 50 and awareness > 0:
		awareness -= 0.2
	elif inVision and awareness >= 15 and awareness <= 100:
		awareness += 0.4
	elif inVision and awareness <= 15:
		awareness += 0.1
	
	
	if in_sight_range and player.stance_state == 0:
		see_check_2.set_deferred("disabled", true)
		see_check_1.target_position = see_check_1.to_local(Vector3(player.position.x,player.position.y+1.4,player.position.z))
		if checkHit == StandingTarget:
			if !inVision:
				inVision = true
			print("Player in vision")
			#print(checkHit)
		else:
			inVision = false
		
	elif in_sight_range and player.stance_state == 1:
		see_check_2.set_deferred("disabled", false)
		see_check_1.target_position = see_check_1.to_local(Vector3(player.position.x,player.position.y+1.4,player.position.z))
		see_check_2.target_position = see_check_2.to_local(Vector3(player.position.x,player.position.y+0.25,player.position.z))
		if checkHit == StandingTarget and checkHit2 == CrouchedTarget:
			if !inVision:
				inVision = true
			print("Player in vision")
			#print(checkHit)
			#print(checkHit2)
		else:
			inVision = false



func _on_detection_area_area_entered(area: Area3D ) -> void:
		in_sight_range = true


func _on_detection_area_area_exited(area: Area3D) -> void:
		in_sight_range = false
