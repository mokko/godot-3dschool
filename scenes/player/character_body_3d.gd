extends CharacterBody3D

# @export variables are available in Inspector.
@export var speed: float = 6
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002  
@export var bob_amplitude: float = 0.05   # up/down amount
@export var bob_frequency: float = 8.0    # speed of bob

# Godot's global project settings; RigidBody3D nodes use the same value automatically
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var bob_time: float = 0.0
var base_camera_position: Vector3

# onready delays loading until $Camera3D is initialized
# $Camera3D is shorthand for $  =  get_node("Camera3D")
@onready var camera: Camera3D = $Camera3D

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	base_camera_position = camera.position
	
func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
	
	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Head/camera bob
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var is_moving := horizontal_speed > 0.1 and is_on_floor()

	if is_moving:
		# Advance along sine wave faster when moving faster
		bob_time += delta * horizontal_speed
		var bob_offset_y = sin(bob_time * bob_frequency) * bob_amplitude
		camera.position = base_camera_position + Vector3(0, bob_offset_y, 0)
	else:
		# Lerp back to rest when not moving
		bob_time = 0.0
		camera.position = camera.position.lerp(base_camera_position, 10.0 * delta)

	# Movement
	var input_dir := Input.get_vector("left", "right", "forwards", "backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)


	move_and_slide()
