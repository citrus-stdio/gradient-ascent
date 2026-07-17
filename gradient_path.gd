extends Node3D

@onready var arrow_arr : Node3D = $arrow_arr

var arrow = preload("res://arrow.tscn")
var new_arrow : Node3D

func gradient3d(f:Callable,pos:Vector3)->Vector3:
	var h = 1e-4
	return Vector3(
		(log(f.call(pos + Vector3(h,0,0))+1e-30) - log(f.call(pos - Vector3(h,0,0))+1e-30)) / (2*h),
		(log(f.call(pos + Vector3(0,h,0))+1e-30) - log(f.call(pos - Vector3(0,h,0))+1e-30)) / (2*h),
		(log(f.call(pos + Vector3(0,0,h))+1e-30) - log(f.call(pos - Vector3(0,0,h))+1e-30)) / (2*h)
	)
	
func gradient2d(f:Callable,pos:Vector2)->Vector2:
	var h = 1e-4
	return Vector2(
		(f.call((pos+Vector2(h,0)).x,(pos+Vector2(h,0)).y)-f.call(pos.x,pos.y))/h,
		(f.call((pos+Vector2(0,h)).x,(pos+Vector2(0,h)).y)-f.call(pos.x,pos.y))/h
	)
	
func gradient_ascent(f:Callable,initial_guess,learning_rate:float,iterations:int):
	var current_pos = initial_guess
	var last_pos = initial_guess
	for i in range(iterations):
		var grad = gradient2d(f,current_pos)
		if grad.length() < 1e-6:
			break
		current_pos += grad*learning_rate
		print("Step ", i, " New Pos: ", current_pos)
		gen_arrow(Vector3(last_pos.x,f.call(last_pos.x,last_pos.y),last_pos.y),Vector3(current_pos.x,f.call(current_pos.x,current_pos.y),current_pos.y),Color(1,1,1))
		last_pos = current_pos
		await get_tree().create_timer(0.1).timeout
	
func gen_arrow(a:Vector3,b:Vector3,c:Color):
	var arrow_length = (a-b).length()
	new_arrow = arrow.instantiate()
	new_arrow.length = arrow_length
	new_arrow.identity = a-b
	arrow_arr.add_child(new_arrow)
	new_arrow.position = a
	new_arrow.look_at(b, Vector3.UP)
	
	new_arrow.get_child(0).position = Vector3(0,0,-arrow_length)
	new_arrow.get_child(1).position = Vector3(0,0,-arrow_length*0.5)
	
	new_arrow.get_child(0).scale = Vector3(0.1,0.1,0.1)
	new_arrow.get_child(1).scale = Vector3(0.1,arrow_length/2,0.1)
	
	var mat_h = new_arrow.get_child(0).get_surface_override_material(0)
	var u_mat_h = mat_h.duplicate()
	new_arrow.get_child(0).set_surface_override_material(0,u_mat_h)
	
	var mat_s = new_arrow.get_child(1).get_surface_override_material(0)
	var u_mat_s = mat_s.duplicate()
	new_arrow.get_child(1).set_surface_override_material(0,u_mat_s)
	
	u_mat_h.albedo_color = c
	u_mat_s.albedo_color = c
	
	# Pushes the material slightly forward in the depth buffer to stop clipping
	u_mat_h.distance_fade_min_distance = 0.0 # Ensure default spacing
	u_mat_h.depth_draw_mode = StandardMaterial3D.DEPTH_DRAW_ALWAYS

	# Use a tiny positive bias
	u_mat_h.bias = 0.01 
	u_mat_s.bias = 0.01
