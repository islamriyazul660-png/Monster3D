extends Node3D

func _ready() -> void:
    _make_environment()
    _make_ground()
    _make_forest()
    _make_path()
    _make_landmarks()

func _make_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.79, 0.9)
    env.ambient_light_energy = 0.65
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    return node

func _make_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    add_child(ground)
    var mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(180, 180)
    mesh.mesh = plane
    mesh.material_override = _mat(Color(0.20, 0.38, 0.16))
    ground.add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(180, 0.5, 180)
    col.shape = shape
    col.position.y = -0.25
    ground.add_child(col)

func _make_forest() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 20261219
    var trunk_mat := _mat(Color(0.25, 0.13, 0.07))
    var leaf_mats := [
        _mat(Color(0.10, 0.30, 0.12)),
        _mat(Color(0.14, 0.38, 0.16)),
        _mat(Color(0.18, 0.34, 0.10))
    ]
    for i in range(95):
        var x := rng.randf_range(-65, 65)
        var z := rng.randf_range(-65, 65)
        if abs(x) < 9 and z > -18 and z < 18:
            continue
        var tree := Node3D.new()
        tree.position = Vector3(x, 0, z)
        add_child(tree)
        var trunk := MeshInstance3D.new()
        var tm := CylinderMesh.new()
        tm.top_radius = 0.22
        tm.bottom_radius = 0.34
        tm.height = rng.randf_range(2.5, 4.0)
        trunk.mesh = tm
        trunk.position.y = tm.height / 2
        trunk.material_override = trunk_mat
        tree.add_child(trunk)
        var crown := MeshInstance3D.new()
        var cm := SphereMesh.new()
        cm.radius = rng.randf_range(1.4, 2.1)
        cm.height = cm.radius * 2.0
        crown.mesh = cm
        crown.position.y = tm.height + cm.radius * 0.45
        crown.material_override = leaf_mats[rng.randi_range(0, 2)]
        tree.add_child(crown)

func _make_path() -> void:
    var path_mat := _mat(Color(0.43, 0.34, 0.22))
    _box(self, Vector3(7, 0.08, 100), Vector3(0, 0.03, -25), path_mat)
    _box(self, Vector3(65, 0.08, 5), Vector3(25, 0.03, -5), path_mat)

func _make_landmarks() -> void:
    var wall := _mat(Color(0.78, 0.68, 0.48))
    var roof := _mat(Color(0.35, 0.12, 0.10))
    for i in range(4):
        var x := -15.0 + i * 10.0
        _box(self, Vector3(5, 3.5, 5), Vector3(x, 1.75, -12), wall)
        _box(self, Vector3(5.8, 1.4, 5.8), Vector3(x, 4.2, -12), roof)
