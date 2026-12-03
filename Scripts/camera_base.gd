extends Node3D


var focused : bool

@export var camera: Camera3D

@export var player: CharacterBody3D
const FOLLOW_SPEED = 4

var camera_rotation: Vector2 = Vector2.ZERO


var mouse_sensitivity: float = 0.001

var base_camera_pos: Vector3 = Vector3(0.75, -0.25, 0.5)


var start_camera_pos: Vector3 = base_camera_pos
var goal_camera_pos: Vector3 = base_camera_pos

var camera_height: float = 0
var crouched: bool = false
var crouched_camera_height: float = -5
var max_y_camera_rotation: float = 1.2
var crouched_max_y_camera_rotation: float = 0.75

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	focused = true

func _input(event: InputEvent) -> void:
	
	if Input.is_action_just_pressed("exit"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			focused = false
			
	if Input.is_action_just_pressed("select"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			pass
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			focused = true

	if event is InputEventMouseMotion:
		var mouse_event: Vector2 = event.screen_relative * mouse_sensitivity
		camera_look(mouse_event)
		
func camera_look(mouse_movement: Vector2) -> void:
	camera_rotation += mouse_movement
	
	transform.basis = Basis()
	player.transform.basis = Basis()
	
	player.rotate_object_local(Vector3(0,1,0), -camera_rotation.x)
	rotate_object_local(Vector3(1,0,0), -camera_rotation.y)

	camera_rotation.y = clamp(camera_rotation.y, -max_y_camera_rotation, max_y_camera_rotation)

func _process(delta):
	
	var weight = 1.1 - exp(-FOLLOW_SPEED * delta)
	camera.position = camera.position.lerp(goal_camera_pos, weight)
	

func _on_player_cam_crouch(state) -> void:
	if state == 1:
		goal_camera_pos = Vector3(goal_camera_pos.x,goal_camera_pos.y - 0.5,goal_camera_pos.z)
		print(goal_camera_pos)
		print(start_camera_pos)
	elif state == 0:
		goal_camera_pos = Vector3(goal_camera_pos.x,goal_camera_pos.y + 0.5,goal_camera_pos.z)
		print(goal_camera_pos)
		print(start_camera_pos)

func aim_camera(fov_strenght) -> void:
	camera.fov *= fov_strenght*0.9
func unaim_camera(fov) -> void:
	camera.fov = fov

func lean_camera(state) -> void:
	if state == 2:
		start_camera_pos = camera.position
		goal_camera_pos = Vector3(goal_camera_pos.x + 0.5,goal_camera_pos.y - 0.5,goal_camera_pos.z - 0.25)
	elif state == 1:
		goal_camera_pos = Vector3(goal_camera_pos.x - 1.5,goal_camera_pos.y - 0.5,goal_camera_pos.z + 0.25)
func unlean_camera(state) -> void:
	if state == 2:
		goal_camera_pos = Vector3(goal_camera_pos.x - 0.5,goal_camera_pos.y + 0.5,goal_camera_pos.z + 0.25)
	elif state == 1:
		goal_camera_pos = Vector3(goal_camera_pos.x + 1.5,goal_camera_pos.y + 0.5,goal_camera_pos.z - 0.25)
