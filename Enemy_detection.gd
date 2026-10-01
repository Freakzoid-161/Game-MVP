extends Area3D
@onready var player: CharacterBody3D = $"player"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
var awareness_int: float = 0.0
var seen: bool = false
enum awareness {oblivious, suspicious, aware}
var awareness_state: awareness = awareness.oblivious
signal aware
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	aware.emit(seen)
	if awareness_int>5 and awareness_state != awareness.suspicious and awareness_state != awareness.aware:
		awareness_state = awareness.suspicious
		print("who are you?")
	if awareness_int<5 and awareness_state != awareness.oblivious:
		awareness_state = awareness.oblivious
		print("musta been nuthin")


func _on_area_entered(area) -> void:
	print("hey")
	awareness_int += 2
	seen = true
func _on_area_exited(area: Area3D) -> void:
	print("bye")
	seen = false



func _on_aware(seen) -> void:
	if seen == true and awareness_int<15:
		awareness_int += 0.01
	elif awareness_int>0:
		awareness_int -= 0.005
