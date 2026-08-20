extends KinematicBody

var jump = 10.0
var gravity = -25.0
var speed = 5.0
var max_speed = 15.0
var mouse_sensitivity = 0.003

var velocity = Vector3.ZERO
var cam
var jump_sound
# init camera
func _ready():
	cam = $Camera
	jump_sound = $Jump
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	var current_speed = Vector3(0, 0, velocity.z).length()
	var dir = Vector3.ZERO
	# keycodes
	if Input.is_action_pressed("move_forward"): dir.z -= 1
	if Input.is_action_pressed("move_backward"): dir.z += 1
	# moving
	if dir != Vector3.ZERO:
		dir = dir.normalized()
		# Z direction
		velocity.z += dir.z * speed * 0.3
		# max speed clamp
		if current_speed > max_speed:
			var clamped = Vector3(0, 0, velocity.z).normalized() * max_speed
			velocity.z = clamped.z
	else:
		# friction
		velocity.x = lerp(velocity.x, 0, 12.0 * delta)
		velocity.z = lerp(velocity.z, 0, 12.0 * delta)
		
		if abs(velocity.x) < 0.01: velocity.x = 0
		if abs(velocity.z) < 0.01: velocity.z = 0
	# jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		jump_sound.play()
		velocity.y = jump
	# gravity
	velocity.y += gravity * delta
	# apply move
	velocity = move_and_slide(velocity, Vector3.UP)
# boosters & jump pads
func jump_pad(boost_vector: Vector3):
	velocity.z = boost_vector.z
	velocity.y = boost_vector.y
	
	var current_speed = Vector3(0, 0, velocity.z).length()
	if current_speed > max_speed:
			var clamped = Vector3(0, 0, velocity.z).normalized() * max_speed
			velocity.z = clamped.z
