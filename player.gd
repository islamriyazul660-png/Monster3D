extends CharacterBody3D

@export var walk_speed := 5.5
@export var run_speed := 9.0
@export var acceleration := 14.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.003

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_input := Vector2.ZERO
var look_delta := Vector2.ZERO
var is_running := false
var camera_pitch := -0.18

@onready var pivot: Node3D = $CameraPivot

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -0.85, 0.25)
        pivot.rotation.x = camera_pitch
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func set_mobile_move(value: Vector2) -> void:
    move_input = value

func set_mobile_look(value: Vector2) -> void:
    rotate_y(-value.x * 0.004)
    camera_pitch = clamp(camera_pitch - value.y * 0.004, -0.85, 0.25)
    pivot.rotation.x = camera_pitch

func set_run(value: bool) -> void:
    is_running = value

func _physics_process(delta: float) -> void:
    var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var input_dir := move_input if move_input.length() > 0.05 else keyboard
    var speed := run_speed if (is_running or Input.is_key_pressed(KEY_SHIFT)) else walk_speed

    var forward := -global_transform.basis.z
    var right := global_transform.basis.x
    var direction := (right * input_dir.x + forward * -input_dir.y).normalized()

    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, 5.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity

    move_and_slide()
