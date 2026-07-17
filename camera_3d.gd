extends Camera3D
class_name camera_script

@export var target: Node3D
@export var distance: float = 15
@export var orbit_speed: float = 1.5
@export var vertical_speed: float = 1.5
@export var height : float = 30
@export var elevation_speed : float = 15
@export var orbit_distance_velocity = 15

var angle: float = 0
var vertical_angle : float = 0

func _ready():
	self.position = Vector3(0,height,0)
func _process(delta):
	if target:
		if Input.is_action_pressed("ui_up"):
			target.global_position.y += elevation_speed * delta
		elif Input.is_action_pressed("ui_down"):
			target.global_position.y -= elevation_speed * delta
			
		if Input.is_action_pressed("ui_right"):
			distance += orbit_distance_velocity * delta
		elif Input.is_action_pressed("ui_left"):
			distance += -orbit_distance_velocity * delta
			
		if Input.is_action_pressed("left"):
			angle += orbit_speed * delta
		elif Input.is_action_pressed("right"):
			angle -= orbit_speed * delta

		if Input.is_action_pressed("up"):
			vertical_angle += vertical_speed * delta
		elif Input.is_action_pressed("down"):
			vertical_angle -= vertical_speed * delta

		vertical_angle = clamp(vertical_angle, -PI/2 + 0.1, PI/2 - 0.1)

		var x = target.global_position.x + distance * cos(vertical_angle) * cos(angle)
		var y = target.global_position.y + distance * sin(vertical_angle)
		var z = target.global_position.z + distance * cos(vertical_angle) * sin(angle)
		
		global_position = Vector3(x, y, z)
		look_at(target.global_position, Vector3.UP)
			
			
