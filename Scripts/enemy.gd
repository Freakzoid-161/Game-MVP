extends CharacterBody3D

@onready var player: CharacterBody3D = $"../playerCharacter"
@onready var see_check_1: RayCast3D = $SeeCheck_1
@onready var see_check_2: RayCast3D = $SeeCheck_2
@onready var detection_area: Area3D = $Head/DetectionArea
@onready var StandingTarget: Area3D = $"../playerCharacter/HeadDetection"
@onready var CrouchedTarget: Area3D = $"../playerCharacter/BodyDetection"

@onready var CombatFadeTimer: Timer = $DetectTimers/ComStateFade
@onready var SusDetect: Timer = $DetectTimers/SuspiciousDetect
@onready var Detect: Timer = $DetectTimers/Detection




@onready var hurt_box: Area3D = $hurt_box

@onready var stateLabel: Label3D = $StateLabel

const BaseStateText_01 = ("STATE : ")
const BaseStateText_02 = ("DEAD? : ")
const BaseStateText_03 = ("HEALTH: ")

var StateText_01 = BaseStateText_01
var StateText_02 = BaseStateText_02
var StateText_03 = BaseStateText_03

var max_health: float = 100
var health: float = max_health


var in_sight_range: bool = false


enum state {OBLIVIOUS ,SUSPICIOUS ,COMBAT}
const state_names := ["OBLIVIOUS", "SUSPICIOUS", "COMBAT"]
var current_state: state = state.OBLIVIOUS
var inVision: bool = false
var awareness =  0 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	stateLabel.text = (StateText_01 + "\n" + StateText_02 + "\n" + StateText_03)
	
	var checkHit = see_check_1.get_collider()
	var checkHit2 = see_check_2.get_collider()
	
	if inVision and current_state == state.OBLIVIOUS and Detect.is_stopped():
		Detect.start()
		print("start(obv)")
		print(inVision)
	elif inVision and current_state == state.SUSPICIOUS and SusDetect.is_stopped():
		SusDetect.start()
		print("start(sus)")
		print(inVision)
	elif !inVision and current_state == state.COMBAT and CombatFadeTimer.is_stopped():
		CombatFadeTimer.start()
		print("start(comfd)")
		print(inVision)
	elif inVision and current_state == state.COMBAT and !CombatFadeTimer.is_stopped():
		CombatFadeTimer.stop()
		print("stop(comfd)")
		print(inVision)
	elif !inVision and current_state == state.SUSPICIOUS and !SusDetect.is_stopped():
		SusDetect.stop()
		print("stop(sus)")
		print(inVision)
	elif !inVision and current_state == state.OBLIVIOUS and !Detect.is_stopped():
		Detect.stop()
		print("stop(obv)")
		print(inVision)
	
	if health <= 0:
		StateText_02 = (BaseStateText_02 + "YES")
		queue_free()
	else:
		StateText_02 = (BaseStateText_02 + "NO")
	StateText_01 = (BaseStateText_01 + state_names[current_state])
	
	
	if in_sight_range and player.stance_state == 0 or in_sight_range and player.stance_state == 2:
		see_check_1.target_position = see_check_1.to_local(Vector3(player.position.x,player.position.y+1.4,player.position.z))
		if checkHit == StandingTarget and in_sight_range:
			if !inVision:
				inVision = true
		
	elif in_sight_range and player.stance_state == 1:
		see_check_1.target_position = see_check_1.to_local(Vector3(player.position.x,player.position.y+1.4,player.position.z))
		see_check_2.target_position = see_check_2.to_local(Vector3(player.position.x,player.position.y+0.25,player.position.z))
		if checkHit == StandingTarget and checkHit2 == CrouchedTarget and in_sight_range:
			if !inVision:
				inVision = true
	else:
		inVision = false



func _on_detection_area_area_entered(area: Area3D ) -> void:
		in_sight_range = true


func _on_detection_area_area_exited(area: Area3D) -> void:
		in_sight_range = false


func _on_hurt_box_hurt(damage) -> void:
	health -= damage
	print("enemy health is: ", health)

func _on_com_state_fade_timeout() -> void:
	current_state = state.SUSPICIOUS


func _on_suspicious_detect_timeout() -> void:
	current_state = state.COMBAT


func _on_detection_timeout() -> void:
	current_state = state.SUSPICIOUS
