extends Node3D

signal crouch
signal lean
signal aim
signal move





func _physics_process(delta) -> void:
		




	# Handle Crouching. More in the camera script
	if Input.is_action_just_pressed("crouch"):
			crouch.emit()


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


	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	move.emit(input_dir)
