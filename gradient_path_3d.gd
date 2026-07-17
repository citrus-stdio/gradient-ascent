extends Node3D

@onready var arrow_arr : Node3D = $arrow_arr
@onready var point_arr : Node3D = $point_arr
@export var label : Label
@export var high : Label

var point = preload("res://point.tscn")
var new_point : MeshInstance3D

var arrow = preload("res://arrow.tscn")
var new_arrow : Node3D
var display = []
var i : int
var current_max : float = 0
@export var maxes  = []

func gradient3d(f:Callable,pos:Vector3)->Vector3:
	var h = 1e-4
	return Vector3(
		(log(f.call(pos + Vector3(h,0,0))+1e-9) - log(f.call(pos - Vector3(h,0,0))+1e-9)) / (2*h),
		(log(f.call(pos + Vector3(0,h,0))+1e-9) - log(f.call(pos - Vector3(0,h,0))+1e-9)) / (2*h),
		(log(f.call(pos + Vector3(0,0,h))+1e-9) - log(f.call(pos - Vector3(0,0,h))+1e-9)) / (2*h)
	)
	
func clear_arrow_arr():
	while i < arrow_arr.get_child_count():
		var child = arrow_arr.get_child(i)
		arrow_arr.remove_child(child)
		child.queue_free()
		
func gradient_ascent(f:Callable,initial_guess,learning_rate:float,iterations:int,flag:bool):
	
	while i < arrow_arr.get_child_count():
		var child = arrow_arr.get_child(i)
		arrow_arr.remove_child(child)
		child.queue_free()
	
	var current_pos = initial_guess
	var last_pos = initial_guess
	var max_expected_density = 0.02
	var low_prob_color = Color(0.0, 0.2, 1.0)  # Pure Blue
	var high_prob_color = Color(1.0, 0.1, 0.1) # Pure Red
	var min_log = log(1e-9) 
	var max_log = log(max_expected_density)
	
	for j in range(iterations):
		var grad = gradient3d(f,current_pos)
		if grad.length() < 1e-6:
			break
		current_pos += grad*learning_rate
		var current_density = f.call(current_pos)
		var log_density = log(max(current_density, 1e-9))
		var intensity = remap(log_density, min_log, max_log, 0.0, 1.0)
		intensity = clamp(intensity, 0.0, 1.0)
		var arrow_color = low_prob_color.lerp(high_prob_color, intensity)
		gen_arrow(last_pos, current_pos, arrow_color)
		last_pos = current_pos
		if flag:
			await get_tree().create_timer(0.005).timeout
	
	var current_val = f.call(current_pos)
	
	if current_val > current_max:
		current_max = current_val
		high.text = "Best Max: "  + str(current_max)
	
	await get_tree().create_timer(0.1).timeout
	display.append(["Start: " + str(initial_guess), "End: " + str(current_pos), "Value: " + str(current_val)])
	if display.size() >= 11:
		display.pop_front()
	var lines = []
	for entry in display:
		var formatted_line = ", ".join(entry) 
		lines.append(formatted_line)
		
	label.text = "\n".join(lines)
	
	maxes.append([current_pos,current_val])
	
func show_maxes():
	for max_pac in maxes:
		new_point = point.instantiate()
		point_arr.add_child(new_point)
		new_point.position = max_pac[0]
		
		var max_expected_density = 0.05
		var low_prob_color = Color(0.0, 0.2, 1.0)
		var high_prob_color = Color(1.0, 0.1, 0.1)
		var min_log = log(1e-9) 
		var max_log = log(max_expected_density)
		
		var log_density = log(max(max_pac[1], 1e-9))
		var intensity = remap(log_density, min_log, max_log, 0.0, 1.0)
		intensity = clamp(intensity, 0.0, 1.0)
		var color = low_prob_color.lerp(high_prob_color, intensity)
		
		var mat = new_point.get_surface_override_material(0)
		var u_mat = mat.duplicate()
		new_point.set_surface_override_material(0,u_mat)
		
		u_mat.albedo_color = color

func gen_arrow(a:Vector3,b:Vector3,c:Color):
	if a.is_equal_approx(b):
		return
	
	var arrow_length = (a-b).length()
	new_arrow = arrow.instantiate()
	new_arrow.length = arrow_length
	new_arrow.identity = a-b
	arrow_arr.add_child(new_arrow)
	new_arrow.position = a
	
	var dir = (b-a).normalized()
	if abs(dir.dot(Vector3.UP)) > 0.99:
		new_arrow.look_at(b,Vector3.FORWARD)
	else:
		new_arrow.look_at(b,Vector3.UP)
	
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
