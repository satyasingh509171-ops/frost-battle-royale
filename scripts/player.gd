extends CharacterBody3D

var speed := 8.0
var health := 100.0
var ammo := 30
var camera_pivot: Node3D
var camera: Camera3D
var shoot_cooldown := 0.0

func _ready():
    var body_mesh = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.8
    body_mesh.mesh = capsule
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.22, 0.34)
    mat.metallic = 0.35
    body_mesh.material_override = mat
    add_child(body_mesh)

    var shape = CollisionShape3D.new()
    var cap_shape = CapsuleShape3D.new()
    cap_shape.radius = 0.48
    cap_shape.height = 1.8
    shape.shape = cap_shape
    add_child(shape)

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.2, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 4.2, 8.5)
    camera.rotation_degrees = Vector3(-18, 0, 0)
    camera.current = true
    camera_pivot.add_child(camera)

func _physics_process(delta):
    shoot_cooldown = max(0.0, shoot_cooldown - delta)
    var input_vec = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var dir = Vector3(input_vec.x, 0, input_vec.y)
    if dir.length() > 0.1:
        velocity.x = dir.x * speed
        velocity.z = dir.z * speed
        rotation.y = atan2(-dir.x, -dir.z)
    else:
        velocity.x = move_toward(velocity.x, 0, speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, speed * 5 * delta)
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = -0.2
    move_and_slide()
    if Input.is_action_pressed("shoot"):
        try_shoot()
    if health <= 0:
        health = 0
        set_physics_process(false)

func try_shoot():
    if shoot_cooldown > 0 or ammo <= 0:
        return
    shoot_cooldown = 0.22
    ammo -= 1
    var space = get_world_3d().direct_space_state
    var origin = camera.global_position
    var forward = -camera.global_transform.basis.z
    var query = PhysicsRayQueryParameters3D.create(origin, origin + forward * 55.0)
    query.exclude = [self]
    var hit = space.intersect_ray(query)
    if hit and hit.collider.name == "FrostBot":
        get_parent().damage_enemy(hit.collider, 35)

func heal():
    if health > 0:
        health = min(100.0, health + 30.0)
