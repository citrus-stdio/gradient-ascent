extends Node3D

@onready var camera : Camera3D = $Camera3D
@onready var graph : MeshInstance3D = $graph
@onready var point_arr : Node3D = $point_arr
@onready var arrow_arr : Node3D = $arrow_arr
@onready var gradient_path : Node3D = $gradient_path
@onready var nucleus : Node3D = $nucleus
@onready var gradient_path_3d : Node3D = $gradient_path_3d
@onready var array_display : Control = $CanvasLayer/array_display

var point = preload("res://point.tscn")
var new_point : MeshInstance3D

var arrow = preload("res://arrow.tscn")
var new_arrow : Node3D

var rotation_speed = PI/8
var rotating = false
var angle : float
var target : Vector3 = Vector3(0,0,0)
var distance : float
var x : float
var y : float
var z : float
var tween : Tween
var offset : Vector3
var point_pos : Vector3

var loops = 0

var rotate_dot = false
var dot_rotation_speed = PI/8
var dot_angle : float
var dot_x : float
var dot_z : float

var gradient : Vector3 = Vector3(pf_px(-3,-2),0,pf_pz(-3,-2))

# shoutout to AdamCYounis on Lospec
var red : Color = Color(1.0, 0.271, 0.451, 1.0)
var blue : Color = Color(0.31, 0.561, 0.729, 1.0)
var white : Color = Color(1,1,1)
var green : Color = Color(0.459, 0.655, 0.263, 1.0)
var brown : Color = Color(0.753, 0.58, 0.451, 1.0)
var pink : Color = Color(0.875, 0.518, 0.647, 1.0)
var orange : Color = Color(0.855, 0.525, 0.243, 1.0)
var purple : Color = Color(0.478, 0.212, 0.482, 1.0)
var yellow : Color = Color(0.91, 0.757, 0.439, 1.0)


var timestamps: Array[float] = [35,44,47,54,132,140,150,162,172,187,188,192,197,201,222,226,228,232,242,244,246,248,250,252,260,265,352,353,360,367,382,386,453,458]

var elapsed_time: float = 30.0

var current_timestamp_index: int = 0

var stops = {
	1 : [Vector3(-28,-5,0),Vector3(-20,-5,0),true],
	2 : [Vector3(-19,-5,-19),Vector3(0,-5,0),true],
	3 : [Vector3(-20,5,-20),Vector3(0,-10,0),true],
	4 : [Vector3(-5,-2,-2),Vector3(-3,nat(-3,-2),-2),true],
	5 : [Vector3(-5,-2,-2),Vector3(-3,nat(-3,-2),-2),false],
	6 : [Vector3(-2,2,0),Vector3(-1,nat(-3,-2),0),true],
	7 : [Vector3(-2,2,0),Vector3(-1,nat(-3,-2),0),false],
	8 : [Vector3(0,0,-5),Vector3(-1,-1,0),true],
	9 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),true],
	10 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),false],
	11 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),false],
	12 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),false],
	13 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),false],
	14 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),false],
	15 : [Vector3(0,0,-5),Vector3(-3,nat(-3,-2),-2),false],
	16 : [Vector3(-5,0,-2),Vector3(-3,nat(-3,-2),-2),true],
	17 : [Vector3(-4,0,-2),Vector3(-3,nat(-3,-2),-2),true],
	18 : [Vector3(-6,5,-6),Vector3(0,-10,0),true],
	19 : [Vector3(-6,5,-6),Vector3(0,-10,0),false],
	20 : [Vector3(0,0,30),Vector3(0,0,0),true],
	21 : [Vector3(0,0,30),Vector3(0,0,0),false],
	22 : [Vector3(0,0,30),Vector3(0,0,0),false],
	23 : [Vector3(0,0,30),Vector3(0,0,0),false],
	24 : [Vector3(0,0,30),Vector3(0,0,0),false],
}
var i : int = 0

func nat(a:float,b:float):
	return -log(1.0 + a * a + b * b)
func pf_px(a:float,b:float):
	return -2*a/(1+a*a+b*b)
func pf_pz(a:float,b:float):
	return -2*b/(1+a*a+b*b)

func _ready():
	# pass control reference to gradient function
	gradient_path_3d.high = array_display.get_child(1)
	gradient_path_3d.label = array_display.get_child(0)
	for child in graph.get_children():
		child.visible = false
	graph.get_child(0).visible = true
	nucleus.visible = false

func _process(delta):
	# animated playthrough 
	if current_timestamp_index >= timestamps.size():
		return

	elapsed_time += delta
	
	if elapsed_time >= timestamps[current_timestamp_index]:
		i+=1
		print("Timestamp reached! Time: ", elapsed_time, " | i is now: ", i)
		
		current_timestamp_index += 1
		print(i)
		if stops.has(i):
			if stops[i][2]:
				move_camera(stops[i][0], stops[i][1])
			target = stops[i][1]
			update_game_state()
			
	if rotating and !tween.is_running():
		x = target.x + distance * cos(angle)
		y = camera.global_position.y
		z = target.z + distance * sin(angle)
		
		camera.global_position = Vector3(x, y, z)
		camera.look_at(target, Vector3.UP)

		angle += rotation_speed * delta
	if rotate_dot:
		var rotating_arrow = arrow_arr.get_child(7)
		var change_arrow = arrow_arr.get_child(8)
		
		
		dot_angle += delta * dot_rotation_speed
		
		dot_x = point_pos.x + cos(dot_angle)
		dot_z = point_pos.z + sin(dot_angle)
		
		
		var dot_pos = Vector3(dot_x,point_pos.y,dot_z)
		
		rotating_arrow.look_at(dot_pos,Vector3.UP)
		
		var arrow_forward = -rotating_arrow.global_transform.basis.z
		var dot_change = gradient.dot(arrow_forward)
		
		change_arrow.position = dot_pos
		
		change_arrow.get_child(0).position = Vector3(0,0,-dot_change)
		change_arrow.get_child(1).position = Vector3(0,0,-dot_change*0.5)
	
		change_arrow.get_child(0).scale = Vector3(0.1,0.1,0.1)
		change_arrow.get_child(1).scale = Vector3(0.1,abs(dot_change)/2,0.1)
		
		if dot_change >= 0:
			change_arrow.get_child(0).scale = Vector3(0.1,0.1,0.1)
		else:
			change_arrow.get_child(0).scale = Vector3(-0.1,-0.1,-0.1)
		
		
func start_rotation():
	target = stops[i][1]
	offset = stops[i][0] - target
	distance = Vector2(offset.x,offset.z).length()
	angle = atan2(offset.z,offset.x)
	rotating = true
	

func update_game_state():
	if i == 1:
		@warning_ignore("narrowing_conversion")
		var cap : int = sqrt(graph.get_child_count()/2.0)
		for a in range(cap):
			graph.get_child(a).visible = true
	elif i == 2:
		@warning_ignore("narrowing_conversion")
		var cap : int = graph.get_child_count()/2.0
		for a in range(cap):
			graph.get_child(a).visible = true
	elif i == 3:
		for child in graph.get_children():
			child.visible = true
		start_rotation()
	elif i == 4:
		rotating = false
		
		for child in graph.get_children():
			var mat = child.get_surface_override_material(0)
			mat.albedo_color = Color(0.7,0.7,0.7,0.2)
			
		new_point = point.instantiate()
		point_arr.add_child(new_point)
		new_point.position = target
		point_pos = target
		
	elif i == 5:
		gen_arrow(target,target+20*Vector3(0,pf_pz(target.x,target.z),1),red)
		gen_arrow(target,target+20*Vector3(1,pf_px(target.x,target.z),0),blue)
		gen_arrow(target,target+20*-1*Vector3(0,pf_pz(target.x,target.z),1),red)
		gen_arrow(target,target+20*-1*Vector3(1,pf_px(target.x,target.z),0),blue)
		
	elif i == 6:
		
		for child in arrow_arr.get_children():
			var mat1 = child.get_child(0).get_surface_override_material(0)
			mat1=mat1.duplicate()
			mat1.albedo_color.a = 0.2
			var mat2 = child.get_child(1).get_surface_override_material(0)
			mat2=mat2.duplicate()
			mat2.albedo_color.a = 0.2
		
		gen_arrow(point_pos,point_pos+Vector3(1,0,2),yellow)
	elif i ==7:
		gen_arrow(point_pos+Vector3(0,2*pf_pz(point_pos.x,point_pos.z),2),point_pos+Vector3(1,pf_px(point_pos.x,point_pos.z)+2*pf_pz(point_pos.x,point_pos.z),2),purple)
		gen_arrow(point_pos,point_pos+Vector3(0,2*pf_pz(point_pos.x,point_pos.z),2),brown)
	elif i == 8:
		gen_arrow(point_pos+Vector3(1,0,2),point_pos+Vector3(1,pf_px(point_pos.x,point_pos.z)+2*pf_pz(point_pos.x,point_pos.z),2),orange)

		start_rotation()
	elif i == 9:
		# generate gradient vector
		rotating = false
		start_rotation()
		gen_arrow(point_pos,point_pos+Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),white)
	elif i == 10:
		gen_arrow(point_pos,point_pos+20*Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),Color(1,1,1,0.5))
		gen_arrow(point_pos,point_pos+20*-1*Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),Color(1,1,1,0.5))	
	elif i == 11:
		gen_arrow(point_pos+Vector3(1,0,2),point_pos+Vector3(21/13.0,0,14/13.0),white)

	elif i == 12:
		gen_arrow(point_pos,point_pos+Vector3(21/13.0,0,14/13.0),green)
	elif i == 13:
		gen_arrow(point_pos,point_pos+Vector3(21/13.0,0,14/13.0)*Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)).length(),orange)
	elif i == 14:
		tween_arrow(arrow_arr.get_child(13),point_pos+Vector3(1,0,2),point_pos+Vector3(1,pf_px(point_pos.x,point_pos.z)+2*pf_pz(point_pos.x,point_pos.z),2),3)
	elif i == 15:
		if loops == 0:
			i = 5
			for a in range(4,14):
				var this_child = arrow_arr.get_child(4)
				arrow_arr.remove_child(this_child)
				this_child.queue_free()
			loops += 1
			rotating = false
		elif loops == 1:
			for a in range(4,14):
				var this_child = arrow_arr.get_child(4)
				arrow_arr.remove_child(this_child)
				this_child.queue_free()
			loops +=1
			gen_arrow(point_pos,point_pos+Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),white)
			gen_arrow(point_pos,point_pos+20*Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),Color(1,1,1,0.5))
			gen_arrow(point_pos,point_pos+20*-1*Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),Color(1,1,1,0.5))	
		
	elif i == 16:
		rotating = false
		gen_arrow(point_pos,point_pos+Vector3(0,0,1),green)
		gen_arrow(point_pos+Vector3(0,0,1),point_pos+Vector3(0,0.3,1),orange)	
		rotate_dot = true
	elif i == 17:
		rotate_dot = false
		for child in arrow_arr.get_children():
			arrow_arr.remove_child(child)
			child.queue_free()
		gen_arrow(point_pos,point_pos+Vector3(pf_px(point_pos.x,point_pos.z),0,pf_pz(point_pos.x,point_pos.z)),white)
	elif i == 18:
		for child in arrow_arr.get_children():
			arrow_arr.remove_child(child)
			child.queue_free()
		gradient_path.gradient_ascent(nat,Vector2(point_pos.x,point_pos.z),0.5,100)
		start_rotation()
	elif i == 19:
		gradient_path.gradient_ascent(nat,Vector2(6,7),0.5,100)
	elif i == 20:
		arrow_arr.visible = false
		point_arr.visible = false
		graph.visible = false
		gradient_path.visible = false
		rotating = false
		nucleus.visible = true
	elif i == 21:
		await gradient_path_3d.gradient_ascent(probability_density,Vector3(10,10,10),0.5,100,true)
	elif i == 22:
		start_rotation()
		for i in range (0,500):
			await gradient_path_3d.gradient_ascent(probability_density,find_plausible_pos(30),0.5,200,false)
	elif i == 23:
		array_display.get_child(0).visible = false
		gradient_path_3d.clear_arrow_arr()
		gradient_path_3d.show_maxes()
	elif i == 24:
		get_tree().quit()
		
		
func move_camera(new_pos: Vector3,look_target: Vector3):
	tween = create_tween()

	tween.tween_property(
		camera,
		"global_position",
		new_pos,
		2.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	var look =  Transform3D.IDENTITY
	look.origin = new_pos
	
	var direction = (look_target-new_pos).normalized()
	var up_vector = Vector3.UP
	if abs(direction.dot(Vector3.UP)) > 0.99:
		up_vector = Vector3.RIGHT
		
	look = look.looking_at(look_target, up_vector)
	
	tween.parallel().tween_property(
		camera,
		"quaternion",
		look.basis.get_rotation_quaternion(),
		2.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	await tween.finished

func tween_arrow(arrow_node: Node3D, new_start: Vector3, new_end: Vector3, duration: float):
	var arrow_tween = create_tween()
	var new_length = (new_start - new_end).length()
	var look = Transform3D.IDENTITY
	look.origin = new_start
	
	var direction = (new_end - new_start).normalized()
	var up_vector = Vector3.UP
	if abs(direction.dot(Vector3.UP)) > 0.99:
		up_vector = Vector3.RIGHT
		
	look = look.looking_at(new_end, up_vector)

	arrow_tween.tween_property(
		arrow_node,
		"global_position",
		new_start,
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	arrow_tween.parallel().tween_property(
		arrow_node,
		"quaternion",
		look.basis.get_rotation_quaternion(),
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	arrow_tween.parallel().tween_property(
		arrow_node,
		"length",
		new_length,
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	await arrow_tween.finished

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
	
	u_mat_h.distance_fade_min_distance = 0.0
	u_mat_h.depth_draw_mode = StandardMaterial3D.DEPTH_DRAW_ALWAYS

func probability_density(position:Vector3) -> float:
	var n = 3
	var Z : float = 1.0
	var r = position.length()
	
	# safeguard
	if r < 1e-6:
		return 0.0
		
	var p : float = 2*r*Z/n
	# radial wave function
	var radial = (1.0/9.0/sqrt(6)) * p * (4-p) * pow(Z,1.5) * exp(-p/2)
	# angular wave function
	var angular = sqrt(3)*position.y/r*pow((1/(4*PI)),0.5)
	
	return pow(radial*angular,2)

func find_plausible_pos2(r_bound:float):
	while true:
		var pos: Vector3 = Vector3(
			randf_range(-r_bound, r_bound),
			randf_range(-r_bound, r_bound),
			randf_range(-r_bound, r_bound)
		)

		if pos.length() > r_bound:
			continue
		return pos
func find_plausible_pos(r_bound: float):
	var r = randf_range(0,r_bound)
	var pos = Vector3.FORWARD.rotated(Vector3.UP, randf_range(0, 2 * PI)).rotated(Vector3.RIGHT, acos(randf_range(-1, 1)))*r

	return pos
