extends Node3D

var player
var enemies: Array = []
var score := 0
var status_label: Label
var health_label: Label
var zone_radius := 42.0
var zone_timer := 0.0
var ability_button: Button

func _ready():
    randomize()
    _make_world()
    _make_player()
    for i in range(8):
        _make_enemy(Vector3(randf_range(-28, 28), 1, randf_range(-28, 28)))
    _make_ui()

func _process(delta):
    zone_timer += delta
    if zone_timer > 8.0:
        zone_timer = 0.0
        zone_radius = max(12.0, zone_radius - 2.0)
        status_label.text = "FROST ZONE SHRINKING!  |  Enemies left: %d" % enemies.size()
    if is_instance_valid(player):
        health_label.text = "HP: %d   |   ELIMS: %d" % [int(player.hp), score]
        if player.global_position.length() > zone_radius:
            player.take_damage(delta * 5.0)
        var cooldown_left: float = player.get_cooldown_left()
        ability_button.disabled = cooldown_left > 0.0
        if cooldown_left > 0.0:
            ability_button.text = "AURA %ds" % int(ceil(cooldown_left))
        else:
            ability_button.text = "HEAL AURA"
    for e in enemies:
        if is_instance_valid(e) and e.global_position.length() > zone_radius:
            e.health -= delta * 2.0

func _make_world():
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.68, 0.82)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 1.25
    add_child(sun)

    var floor_body = StaticBody3D.new()
    floor_body.name = "SnowGround"
    var mesh = MeshInstance3D.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(100, 100)
    mesh.mesh = plane
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.78, 0.88, 0.96)
    mat.roughness = 0.95
    mesh.material_override = mat
    floor_body.add_child(mesh)
    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(100, 0.5, 100)
    collision.shape = shape
    collision.position.y = -0.25
    floor_body.add_child(collision)
    add_child(floor_body)

    for i in range(34):
        var x = randf_range(-44, 44)
        var z = randf_range(-44, 44)
        if Vector2(x, z).length() < 8:
            continue
        _make_ice_rock(Vector3(x, 0, z), randf_range(0.7, 2.2))

func _make_ice_rock(pos: Vector3, scale_value: float):
    var body = StaticBody3D.new()
    body.position = pos
    var mi = MeshInstance3D.new()
    var box = BoxMesh.new()
    box.size = Vector3(2.2, 2.5, 2.2) * scale_value
    mi.mesh = box
    mi.position.y = box.size.y * 0.5
    var m = StandardMaterial3D.new()
    m.albedo_color = Color(0.42, 0.62, 0.74)
    m.metallic = 0.15
    m.roughness = 0.35
    mi.material_override = m
    body.add_child(mi)
    var cs = CollisionShape3D.new()
    var sh = BoxShape3D.new()
    sh.size = box.size
    cs.shape = sh
    cs.position.y = box.size.y * 0.5
    body.add_child(cs)
    add_child(body)

func _make_player():
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(load("res://scripts/player.gd"))
    player.position = Vector3(0, 1, 0)
    add_child(player)
    player.died.connect(func(): player.set_physics_process(false))

func _make_enemy(pos: Vector3):
    var enemy = CharacterBody3D.new()
    enemy.name = "FrostBot"
    enemy.set_script(load("res://scripts/enemy.gd"))
    enemy.position = pos
    enemy.main = self
    add_child(enemy)
    enemies.append(enemy)

func damage_enemy(enemy, amount):
    if not is_instance_valid(enemy):
        return
    enemy.health -= amount
    if enemy.health <= 0:
        enemies.erase(enemy)
        score += 1
        enemy.queue_free()
        if enemies.is_empty():
            status_label.text = "VICTORY! YOU ARE THE LAST SURVIVOR!"

func _make_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    var panel = PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.custom_minimum_size = Vector2(420, 76)
    layer.add_child(panel)
    var col = VBoxContainer.new()
    panel.add_child(col)
    status_label = Label.new()
    status_label.text = "FROST BATTLE ROYALE  |  Survive the frost zone!"
    col.add_child(status_label)
    health_label = Label.new()
    health_label.text = "HP: 100   |   ELIMS: 0"
    col.add_child(health_label)

    var help = Label.new()
    help.text = "WASD: move  •  Shift: sprint  •  Space: jump  •  Ctrl: crouch  •  Q: heal aura  •  Left click: shoot"
    help.position = Vector2(18, 104)
    layer.add_child(help)

    var fire = Button.new()
    fire.text = "FIRE"
    fire.position = Vector2(1080, 570)
    fire.size = Vector2(150, 100)
    fire.pressed.connect(func(): player.try_shoot())
    layer.add_child(fire)

    ability_button = Button.new()
    ability_button.text = "HEAL AURA"
    ability_button.position = Vector2(880, 570)
    ability_button.size = Vector2(180, 100)
    ability_button.pressed.connect(func(): player.try_use_ability())
    layer.add_child(ability_button)
