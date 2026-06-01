extends CharacterBody3D

@export var move_speed: float = 18.0
@export var fast_multiplier: float = 3.0
@export var mouse_sensitivity: float = 0.002
@export var speed_step: float = 2.0
@export var min_speed: float = 2.0
@export var max_speed: float = 80.0

var look_active := false
var pitch := 0.0
var yaw := 0.0

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	camera.current = true
	pitch = rotation.x
	yaw = rotation.y


func _exit_tree() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("right_click"):
		look_active = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_released("right_click"):
		look_active = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseMotion and look_active:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, deg_to_rad(-89.0), deg_to_rad(89.0))
		rotation = Vector3(pitch, yaw, 0.0)

	if event.is_action_pressed("mouse_wheel_up"):
		move_speed = clamp(move_speed + speed_step, min_speed, max_speed)
	elif event.is_action_pressed("mouse_wheel_down"):
		move_speed = clamp(move_speed - speed_step, min_speed, max_speed)


func _physics_process(_delta: float) -> void:
	var forward_axis := 0.0
	var strafe_axis := 0.0
	var vertical_axis := 0.0

	if Input.is_action_pressed("up"):
		forward_axis += 1.0
	if Input.is_action_pressed("down"):
		forward_axis -= 1.0
	if Input.is_action_pressed("right"):
		strafe_axis += 1.0
	if Input.is_action_pressed("left"):
		strafe_axis -= 1.0
	if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE):
		vertical_axis += 1.0
	if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_C):
		vertical_axis -= 1.0

	var movement := Vector3.ZERO
	movement += -global_transform.basis.z * forward_axis
	movement += global_transform.basis.x * strafe_axis
	movement += Vector3.UP * vertical_axis

	if movement == Vector3.ZERO:
		velocity = Vector3.ZERO
		return

	var speed := move_speed
	if Input.is_key_pressed(KEY_SHIFT):
		speed *= fast_multiplier

	velocity = movement.normalized() * speed
	move_and_slide()


func take_damage(_damage: float) -> void:
	pass
