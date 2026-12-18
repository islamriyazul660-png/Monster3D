extends Node3D
class_name CinematicEvolution

signal evolution_finished(new_form: String)

@export var species_id := "pyrokit"
@export var start_level := 16

var _busy := false
var _visual: Node3D
var _aura: MeshInstance3D
var _particles: GPUParticles3D
var _label: Label3D
var _current_form := "Pyrokit"

const FORMS := {
    "pyrokit": [
        {"name":"Pyrokit", "color":Color(1.0,0.34,0.10), "accent":Color(1.0,0.78,0.12), "scale":0.85},
        {"name":"Flarelynx", "color":Color(1.0,0.18,0.04), "accent":Color(1.0,0.85,0.25), "scale":1.12},
        {"name":"Solardrake", "color":Color(0.65,0.08,0.025), "accent":Color(1.0,0.93,0.45), "scale":1.48}
    ],
    "aquafin": [
        {"name":"Aquafin", "color":Color(0.10,0.62,0.95), "accent":Color(0.55,0.95,1.0), "scale":0.85},
        {"name":"Tideray", "color":Color(0.04,0.38,0.82), "accent":Color(0.45,0.92,1.0), "scale":1.12},
        {"name":"Leviacrest", "color":Color(0.025,0.20,0.56), "accent":Color(0.68,1.0,1.0), "scale":1.48}
    ],
    "mossling": [
        {"name":"Mossling", "color":Color(0.24,0.62,0.20), "accent":Color(0.75,0.95,0.35), "scale":0.85},
        {"name":"Thornbuck", "color":Color(0.12,0.42,0.13), "accent":Color(0.55,0.88,0.22), "scale":1.12},
        {"name":"Elderhorn", "color":Color(0.06,0.28,0.10), "accent":Color(0.85,0.92,0.38), "scale":1.48}
    ]
}

func _ready() -> void:
    _build_stage(0)
    _current_form = FORMS.get(species_id, FORMS["pyrokit"])[0]["name"]

func play_evolution(target_level: int) -> void:
    if _busy:
        return
    var stages: Array = FORMS.get(species_id, FORMS["pyrokit"])
    var target_index := 0
    if target_level >= 36:
        target_index = 2
    elif target_level >= 16:
        target_index = 1
    if target_index == 0 or stages[target_index]["name"] == _current_form:
        return

    _busy = true
    var target: Dictionary = stages[target_index]
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

    # 1. Anticipation: creature crouches and aura gathers.
    _set_aura(target["accent"], 0.0)
    tween.tween_property(_visual, "scale", Vector3.ONE * 0.62, 0.55)
    tween.parallel().tween_property(_aura, "scale", Vector3(1.0, 0.15, 1.0), 0.55)
    tween.tween_callback(func(): _emit_burst(target["accent"], 65))
    tween.tween_interval(0.35)

    # 2. Transformation flash: silhouette grows inside a light shell.
    tween.tween_property(_aura, "scale", Vector3(2.7, 2.7, 2.7), 0.75)
    tween.parallel().tween_property(_aura, "transparency", 0.12, 0.5)
    tween.parallel().tween_property(_visual, "scale", Vector3.ONE * 0.08, 0.38)
    tween.tween_callback(func(): _build_stage(target_index))
    tween.tween_property(_visual, "scale", Vector3.ONE * float(target["scale"]) * 1.18, 0.8)
    tween.parallel().tween_property(_aura, "transparency", 0.78, 0.8)
    tween.tween_callback(func(): _emit_burst(target["accent"], 110))
    tween.tween_interval(0.25)

    # 3. Reveal: settle into the new form and celebrate.
    tween.tween_property(_visual, "scale", Vector3.ONE * float(target["scale"]), 0.45)
    tween.parallel().tween_property(_aura, "scale", Vector3.ONE * 1.2, 0.6)
    tween.tween_callback(func():
        _current_form = str(target["name"])
        _label.text = _current_form
        evolution_finished.emit(_current_form)
        _busy = false
    )

func _build_stage(index: int) -> void:
    var stages: Array = FORMS.get(species_id, FORMS["pyrokit"])
    var data: Dictionary = stages[index]
    if is_instance_valid(_visual):
        _visual.queue_free()
    _visual = Node3D.new()
    _visual.name = "MonsterVisual"
    add_child(_visual)

    var body_mat := _material(data["color"], data["accent"])
    var accent_mat := _material(data["accent"], data["accent"])
    var body := MeshInstance3D.new()
    var body_mesh := SphereMesh.new()
    body_mesh.radius = 0.68 + index * 0.12
    body_mesh.height = body_mesh.radius * 1.75
    body.mesh = body_mesh
    body.position.y = 0.95 + index * 0.1
    body.material_override = body_mat
    _visual.add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.42 + index * 0.07
    head_mesh.height = head_mesh.radius * 2.0
    head.mesh = head_mesh
    head.position = Vector3(0, 1.72 + index * 0.13, -0.32)
    head.material_override = body_mat
    _visual.add_child(head)

    # Decorative horns/crest increase with each evolution stage.
    for side in [-1.0, 1.0]:
        var horn := MeshInstance3D.new()
        var horn_mesh := ConeMesh.new()
        horn_mesh.bottom_radius = 0.16 + index * 0.07
        horn_mesh.height = 0.55 + index * 0.32
        horn.mesh = horn_mesh
        horn.position = Vector3(side * (0.28 + index * 0.08), 2.12 + index * 0.18, -0.28)
        horn.rotation.z = -side * 0.35
        horn.material_override = accent_mat
        _visual.add_child(horn)

    _visual.scale = Vector3.ONE * float(data["scale"])
    if not is_instance_valid(_label):
        _label = Label3D.new()
        _label.position = Vector3(0, 3.6, 0)
        _label.font_size = 48
        _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        add_child(_label)
    _label.text = str(data["name"])

    if not is_instance_valid(_aura):
        _aura = MeshInstance3D.new()
        var aura_mesh := SphereMesh.new()
        aura_mesh.radius = 1.4
        aura_mesh.height = 2.8
        _aura.mesh = aura_mesh
        add_child(_aura)
    _aura.material_override = _aura_material(data["accent"])
    _aura.position.y = 1.35
    _aura.scale = Vector3.ONE * 1.15

    if not is_instance_valid(_particles):
        _particles = GPUParticles3D.new()
        _particles.amount = 180
        _particles.lifetime = 1.8
        _particles.emitting = false
        var process := ParticleProcessMaterial.new()
        process.direction = Vector3(0, 1, 0)
        process.spread = 180.0
        process.initial_velocity_min = 1.0
        process.initial_velocity_max = 4.2
        process.gravity = Vector3(0, 0.5, 0)
        process.scale_min = 0.035
        process.scale_max = 0.12
        _particles.process_material = process
        var particle_mesh := SphereMesh.new()
        particle_mesh.radius = 0.08
        particle_mesh.height = 0.16
        _particles.draw_pass_1 = particle_mesh
        add_child(_particles)
    _particles.position.y = 1.2
    _particles.modulate = data["accent"]

func _material(color: Color, emission: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.38
    mat.metallic = 0.08
    mat.emission_enabled = true
    mat.emission = emission * 0.12
    return mat

func _aura_material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(color.r, color.g, color.b, 0.18)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 1.7
    return mat

func _set_aura(color: Color, transparency: float) -> void:
    var mat := _aura_material(color)
    mat.albedo_color.a = 1.0 - transparency
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _aura.material_override = mat
    _aura.scale = Vector3.ONE * 0.2

func _emit_burst(color: Color, amount: int) -> void:
    _particles.modulate = color
    _particles.amount = amount
    _particles.restart()
    _particles.emitting = true
