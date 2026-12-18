extends CanvasLayer

var player: CharacterBody3D
var joy_origin := Vector2.ZERO
var joy_active := false
var look_active := false
var last_look := Vector2.ZERO
var joy_value := Vector2.ZERO
var status: Label

func _ready() -> void:
    player = get_parent().get_node("Player")
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    status = Label.new()
    status.text = "MONSTER-X 3D  |  Explore the wild"
    status.position = Vector2(24, 18)
    status.add_theme_font_size_override("font_size", 22)
    status.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(status)

    var help := Label.new()
    help.text = "Left: Move  •  Right: Look  •  RUN: Sprint"
    help.position = Vector2(24, 52)
    help.add_theme_font_size_override("font_size", 15)
    help.add_theme_color_override("font_color", Color(0.95,0.95,0.95))
    root.add_child(help)

    var run_button := Button.new()
    run_button.text = "RUN"
    run_button.position = Vector2(1080, 575)
    run_button.size = Vector2(130, 90)
    run_button.add_theme_font_size_override("font_size", 24)
    root.add_child(run_button)
    run_button.button_down.connect(func(): player.set_run(true))
    run_button.button_up.connect(func(): player.set_run(false))

    var jump_button := Button.new()
    jump_button.text = "JUMP"
    jump_button.position = Vector2(1080, 470)
    jump_button.size = Vector2(130, 80)
    root.add_child(jump_button)
    jump_button.pressed.connect(func(): player.velocity.y = player.jump_velocity)

    var tip := Label.new()
    tip.text = "Prototype build • Monster encounters coming next"
    tip.position = Vector2(24, 670)
    tip.add_theme_font_size_override("font_size", 14)
    tip.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(tip)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.48:
                joy_active = true
                joy_origin = event.position
                joy_value = Vector2.ZERO
            else:
                look_active = true
                last_look = event.position
        else:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.48:
                joy_active = false
                joy_value = Vector2.ZERO
                player.set_mobile_move(Vector2.ZERO)
            else:
                look_active = false
    elif event is InputEventScreenDrag:
        if joy_active:
            var delta := event.position - joy_origin
            joy_value = Vector2(clamp(delta.x / 75.0, -1, 1), clamp(delta.y / 75.0, -1, 1))
            player.set_mobile_move(joy_value)
        elif look_active:
            var delta := event.position - last_look
            player.set_mobile_look(delta)
            last_look = event.position
