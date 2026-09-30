extends CharacterBody3D

@export var standing_collission: CollisionShape3D

@export var un_crouch_check: RayCast3D
@export var body: MeshInstance3D

@export var camera_base: Node3D
@export var crouch_cam_pos: Node3D
@export var stand_cam_pos: Node3D

var moving: bool = false

enum stance {stand,crouch}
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
var SPEED: float = speed_base
const JUMP_VELOCITY = 0






func _physics_process(delta) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		




	# Handle Crouching. More in the camera script
	if Input.is_action_just_pressed("crouch") and is_on_floor():
		if stance_state == stance.stand:
			standing_collission.set_deferred("disabled", true)
			stance_state = stance.crouch
			camera_base.crouch_camera()
			SPEED *=  speed_crouched_mult
		elif !un_crouch_check.is_colliding() and stance_state == stance.crouch:
			standing_collission.set_deferred("disabled", false)
			stance_state = stance.stand
			camera_base.uncrouch_camera()
			SPEED /= speed_crouched_mult


	if Input.is_action_pressed("aim") and is_on_floor():
		if !aimed:
			aimed = true
			camera_base.aim_camera(aim_fov_strength)
			SPEED *= speed_aimed_mult
	if Input.is_action_just_released("aim") and is_on_floor():
		aimed = false
		camera_base.unaim_camera(90)
		SPEED /= speed_aimed_mult

	if Input.is_action_just_pressed("leftlean") and is_on_floor and lean_state != lean.lean_right:
		lean_state = lean.lean_left
		camera_base.lean_camera(lean_state)
		SPEED *= speed_leaned_mult
	if Input.is_action_just_released("leftlean") and is_on_floor and lean_state == lean.lean_left:
		camera_base.unlean_camera(lean_state)
		lean_state = lean.none
		SPEED /= speed_leaned_mult
		
	if Input.is_action_just_pressed("rightlean") and is_on_floor and lean_state != lean.lean_left:
		lean_state = lean.lean_right
		camera_base.lean_camera(lean_state)
		SPEED *= speed_leaned_mult
	if Input.is_action_just_released("rightlean") and is_on_floor and lean_state == lean.lean_right:
		camera_base.unlean_camera(lean_state)
		lean_state = lean.none
		SPEED /= speed_leaned_mult


	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		moving
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		!moving

	move_and_slide()
