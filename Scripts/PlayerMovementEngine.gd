extends CharacterBody3D
@onready var standing_collission: CollisionShape3D = $StandingCollission
@onready var un_crouch_check: RayCast3D = $unCrouchCheck
@onready var body: MeshInstance3D = $Body

@onready var camera_base: Node3D = $Body/CameraBase
@onready var standing_detection_collider: CollisionShape3D = $StandingDetection/StandingDetectionCollider
@onready var crouched_detection_collider: CollisionShape3D = $CrouchedDetection/CrouchedDetectionCollider
@onready var message: Label = $"../Control/Message"





var moving: bool = false
signal cam_crouch

var isDead = false
enum stance {stand,crouch,run}
enum lean {none,lean_left,lean_right}


var lean_state: lean = lean.none
var stance_state: stance = stance.stand
var aimed: bool = false

const fov = 90
const aim_fov_strength = 1
const speed_base = 3.5
const speed_aimed_mult = 0.75
const speed_crouched_mult = 0.75
const speed_leaned_mult = 0.25
const speed_run_mult = 1.5
var SPEED: float = speed_base
var jump_velocity: float = 2.5

var max_health: float = 100
var health: float = max_health
# Called when the node enters the scene tree for the first time.

	
func _physics_process(delta) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	
	if health <= 0:
		isDead = true
		message.text = ("STOP!" + "\n" + "YOU ARE DEAD!")
		print("and im dead")





func _on_controller_crouch() -> void:
	if stance_state == stance.stand:
		standing_collission.set_deferred("disabled", true)
		stance_state = stance.crouch
		cam_crouch.emit(stance_state)
		SPEED *=  speed_crouched_mult
	elif !un_crouch_check.is_colliding() and stance_state == stance.crouch:
		standing_collission.set_deferred("disabled", false)
		stance_state = stance.stand
		cam_crouch.emit(stance_state)
		SPEED /= speed_crouched_mult

func _on_controller_aim() -> void:
		if !aimed:
			aimed = true
			camera_base.aim_camera(aim_fov_strength)
			SPEED *= speed_aimed_mult
		elif aimed:
			aimed = false
			camera_base.unaim_camera(90)
			SPEED /= speed_aimed_mult

func _on_controller_lean(dir,state) -> void:
	if dir ==1 and state == 1 and is_on_floor and lean_state != lean.lean_right and lean_state != lean.lean_left:
		lean_state = lean.lean_left
		camera_base.lean_camera(lean_state)
		SPEED *= speed_leaned_mult
	elif dir ==1 and  state == 2 and is_on_floor and lean_state == lean.lean_left:
		camera_base.unlean_camera(lean_state)
		lean_state = lean.none
		SPEED /= speed_leaned_mult
	if dir ==2 and  state == 1 and is_on_floor and lean_state != lean.lean_left and lean_state != lean.lean_right:
		lean_state = lean.lean_right
		camera_base.lean_camera(lean_state)
		SPEED *= speed_leaned_mult
	elif dir ==2 and  state == 2 and is_on_floor and lean_state == lean.lean_right:
		camera_base.unlean_camera(lean_state)
		lean_state = lean.none
		SPEED /= speed_leaned_mult

func _on_controller_run() -> void:
	if stance_state == stance.stand:
		stance_state = stance.run
		SPEED *=  speed_run_mult
	elif stance_state == stance.run:
		stance_state = stance.stand
		SPEED /= speed_run_mult

func _on_controller_jump() -> void:
	velocity.y = jump_velocity




	


func _on_controller_move(input_dir) -> void:
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		moving
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		!moving





func _on_hurt_box_phurt(damage) -> void:
	health -= damage
	print("yeah it hurts alright")
