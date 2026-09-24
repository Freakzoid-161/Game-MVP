extends CharacterBody3D

@export var standing_collission: CollisionShape3D

@export var un_crouch_check: RayCast3D

@export var camera_base: Node3D
@export var crouch_cam_pos: Node3D
@export var stand_cam_pos: Node3D


const SPEED = 5.0
const JUMP_VELOCITY = 0
var crouched: bool = false


func _physics_process(delta) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta



	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("crouch") and is_on_floor():
		if !crouched:
			standing_collission.set_deferred("disabled", true)
			crouched = true
			camera_base.crouched = true
			camera_base.crouch_camera()
		elif !un_crouch_check.is_colliding():
			standing_collission.set_deferred("disabled", false)
			crouched = false
			camera_base.crouched = false
			camera_base.uncrouch_camera()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
