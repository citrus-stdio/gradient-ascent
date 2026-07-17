extends MeshInstance3D

var line = preload("res://line.tscn")
var redline = preload("res://redline.tscn")
var blueline = preload("res://blueline.tscn")

@export var line_width = 0.1

func _ready():
	graph(nat,30,30,0.5)

func inv_dip(x:float,z:float):
	return -dip(x,z)

func nat(x:float,z:float):
	return -log(1.0 + x * x + z * z)
func usecase(x:float, z:float):
	return x*x*x-3*x-z*z*z+3*z
func ripple(x: float, z: float):
	var r = sqrt(x*x + z*z)

	return (
		sin(3.0 * r - atan2(z, x) * 4.0)
		+ 0.5 * cos(2.0 * x)
		+ 0.5 * sin(2.0 * z)
	) * 2.0
func canyon(x: float, z: float):
	return (
		4.0 * sin(x * 0.7)
		* cos(z * 0.7)
		+ 0.5 * x
		- 0.03 * (x*x + z*z)
		+ 2.0 * sin(sqrt(x*x + z*z) * 2.5)
	)
func saddle(x: float, z: float):
	return (
		(x*x - z*z) * 0.08
		+ 2.0 * sin(x)
		* cos(z)
	)
func blackhole(x: float, z: float):
	var r = sqrt(x*x + z*z) + 0.001

	return (
		-10.0 / r
		+ sin(r * 6.0)
	)
func scifi(x: float, z: float):
	return (
		3.0 * sin(x * 0.3)
		+ 2.0 * cos(z * 0.4)
		+ 1.5 * sin(x + z)
		+ 0.7 * cos(sqrt(x*x + z*z) * 3.0)
	)
func chaos(x: float, z: float):
	return (
		sin(x * z)
		+ cos(x*x - z*z)
		+ sin(sqrt(x*x + z*z) * 4.0)
	)
func mandelbrot(x: float, z: float):
	var r = sqrt(x*x + z*z)

	return (
		sin(r*r)
		* cos(3.0 * atan2(z, x))
		* 3.0
	)
func dip(x:float,z:float):
	return -20*exp(-0.2*sqrt(0.5*(x*x+z*z)))-exp(0.5*cos(2*PI*x)+cos(2*PI*z))+20
	
func graph(f:Callable,steps_x:int,steps_z:int,step_size:float):
	var newline : MeshInstance3D
	var dist : float
	var z2 : float
	var x2 : float
	var y1 : float
	var y2 : float
	var p1 : Vector3
	var p2 : Vector3
	print(Vector3(-steps_x*step_size,f.call(-steps_x*step_size,-steps_z*step_size),steps_z*step_size))
	# generate z ward lines
	for x in range(-steps_x,steps_x):
		x2 = x*step_size
		for z in range(-steps_z,steps_z):
			z2 = z*step_size
			y1 = f.call(x2,z2)
			y2 = f.call(x2,z2+step_size)
			p1 = Vector3(x2,y1,z2)
			p2 = Vector3(x2,y2,z2+step_size)
			dist = (p2-p1).length()
			newline = blueline.instantiate()
			self.add_child(newline)
			newline.position = (p1+p2)*0.5
			newline.look_at(p2)
			newline.rotate_x(PI/2)
			newline.scale = Vector3(line_width,dist*0.5,line_width)
	
	for z in range(-steps_z,steps_z):
		z2 = z*step_size
		for x in range(-steps_x,steps_x):
			x2 = x*step_size
			y1 = f.call(x2,z2)
			y2 = f.call(x2+step_size,z2)
			p1 = Vector3(x2,y1,z2)
			p2 = Vector3(x2+step_size,y2,z2)
			dist = (p2-p1).length()
			newline = redline.instantiate()
			self.add_child(newline)
			newline.position = (p1+p2)*0.5
			newline.look_at(p2)
			newline.rotate_z(PI/2)
			newline.scale = Vector3(line_width,dist*0.5,line_width)
