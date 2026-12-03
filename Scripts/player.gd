extends Node3D

signal crouch
signal lean
signal aim
signal move
signal run
signal shoot
signal jump

@onready var camera_base: Node3D = $"../Body/CameraBase"




func _physics_process(delta) -> void:

	if Input.is_action_just_pressed("select"):
		if camera_base.focused == true:
			shoot.emit(true)
		else:
			pass
	if Input.is_action_just_released("select"):
		if camera_base.focused == true:
			shoot.emit(false)
		else:
			pass

	# Handle Crouching. More in the camera script
	if Input.is_action_just_pressed("crouch"):
			crouch.emit()

	if Input.is_action_just_pressed("jump"):
		jump.emit()

	if Input.is_action_just_pressed("aim"):
		aim.emit()
	if Input.is_action_just_released("aim"):
		aim.emit()

	if Input.is_action_just_pressed("leftlean"):
		lean.emit(1,1)
	if Input.is_action_just_released("leftlean"):
		lean.emit(1,2)
	if Input.is_action_just_pressed("rightlean"):
		lean.emit(2,1)
	if Input.is_action_just_released("rightlean"):
		lean.emit(2,2)

	if Input.is_action_just_pressed("run"):
		run.emit()
	if Input.is_action_just_released("run"):
		run.emit()

		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	move.emit(input_dir)
