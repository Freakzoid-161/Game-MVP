extends Node3D




@export var camera: Camera3D

@export var player: CharacterBody3D


var camera_rotation: Vector2 = Vector2.ZERO


var mouse_sensitivity: float = 0.001


var camera_height: float = 0
var crouched: bool = false
var crouched_camera_height: float = -5
var max_y_camera_rotation: float = 1
var crouched_max_y_camera_rotation: float = 0.75

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _input(event: InputEvent) -> void:
	
	if Input.is_action_just_pressed("exit"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			
	if Input.is_action_just_pressed("select"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			pass
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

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


func crouch_camera() -> void:
	set_position(Vector3(0,0,0))
func uncrouch_camera() -> void:
	set_position(Vector3(0,1,0))
