extends "res://scripts/battle_royale_character.gd"
## ============================================================================
##  FROST BATTLE ROYALE  --  Player  (SATYA BATTLE ARENA)
## ============================================================================
##  Movement (walk / sprint / jump / crouch) aur Healing Aura ability ka
##  sara logic base script me hai:  scripts/battle_royale_character.gd
##
##  Ye script usme game ke liye 3 cheezein add karta hai:
##    1. Capsule body + collision shape + third-person camera (code se bante hain)
##    2. Shooting (left mouse / FIRE button)
##    3. Player ko movement ki direction me ghumana
##
##  Controls:
##     WASD = chalo, Shift = sprint, Space = jump, Ctrl = crouch,
##     Q = Healing Aura, Left click = shoot
## ============================================================================

var ammo: int = 30
var shoot_cooldown: float = 0.0
var camera: Camera3D
var camera_pivot: Node3D


func _ready() -> void:
	# Web / mobile ke liye: mouse lock band, taaki FIRE aur AURA buttons click ho sakein
	use_mouse_look = false
	debug_damage_key = false        # "T" wala test damage game me nahi chahiye

	_build_body()
	_build_camera()

	super._ready()                  # base script: HP, aura, Head ka reference, etc.


## Capsule body + collision shape (pehle ye main.gd banata tha, ab yahan).
func _build_body() -> void:
	if get_node_or_null("CollisionShape3D") == null:
		var shape := CollisionShape3D.new()
		shape.name = "CollisionShape3D"
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.48
		capsule.height = 1.8
		shape.shape = capsule
		add_child(shape)

	var body_mesh := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.48
	capsule_mesh.height = 1.8
	body_mesh.mesh = capsule_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.22, 0.34)
	mat.metallic = 0.35
	body_mesh.material_override = mat
	add_child(body_mesh)


## Head node + camera (camera player ke peeche aur thoda upar).
func _build_camera() -> void:
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.2, 0.0)   # crouch me base script isi ko neeche karta hai
	add_child(head)

	camera_pivot = Node3D.new()
	head.add_child(camera_pivot)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, 4.2, 8.5)
	camera.rotation_degrees = Vector3(-18.0, 0.0, 0.0)
	camera.current = true
	camera_pivot.add_child(camera)


func _physics_process(delta: float) -> void:
	# Third-person: player ko movement ki direction me ghuma do
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input_dir.length() > 0.1:
		rotation.y = atan2(-input_dir.x, -input_dir.y)

	super._physics_process(delta)   # base script ka movement + aura logic

	# --- Shooting ---
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	if Input.is_action_pressed("shoot"):
		try_shoot()


## Left mouse / FIRE button se call hota hai.
func try_shoot() -> void:
	if shoot_cooldown > 0.0 or ammo <= 0:
		return
	shoot_cooldown = 0.22
	ammo -= 1

	var space := get_world_3d().direct_space_state
	var origin := camera.global_position
	var forward := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 55.0)
	query.exclude = [self]
	var hit := space.intersect_ray(query)
	if hit and hit.collider.name == "FrostBot":
		get_parent().damage_enemy(hit.collider, 35)
