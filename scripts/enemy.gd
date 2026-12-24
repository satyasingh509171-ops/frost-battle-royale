extends CharacterBody3D

var health := 100.0
var speed := 3.2
var main
var attack_timer := 0.0

func _ready():
    var mesh_instance = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 1.8
    mesh_instance.mesh = mesh
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.72, 0.18, 0.22)
    mat.metallic = 0.2
    mesh_instance.material_override = mat
    add_child(mesh_instance)
    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.8
    collision.shape = shape
    add_child(collision)

func _physics_process(delta):
    if not is_instance_valid(main) or not is_instance_valid(main.player):
        return
    var target = main.player.global_position
    var flat = target - global_position
    flat.y = 0
    if flat.length() > 2.2:
        var dir = flat.normalized()
        velocity.x = dir.x * speed
        velocity.z = dir.z * speed
        rotation.y = atan2(-dir.x, -dir.z)
    else:
        velocity.x = 0
        velocity.z = 0
        attack_timer -= delta
        if attack_timer <= 0:
            attack_timer = 1.0
            main.player.take_damage(7.0)
    if not is_on_floor():
        velocity.y -= 22 * delta
    else:
        velocity.y = -0.2
    move_and_slide()
