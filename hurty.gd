extends Area3D
signal Phurt


func Player_hit(damage):
	Phurt.emit(damage)
