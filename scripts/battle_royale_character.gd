extends CharacterBody3D
## ============================================================================
##  SATYA BATTLE ARENA  --  3D Battle Royale Character Controller
##  Engine: Godot 4.x (GDScript)
## ============================================================================
##  Is script me kya-kya hai:
##    1. Movement  ->  Walk / Sprint / Jump / Crouch  (FPS style 3D)
##    2. Special Ability  ->  "Healing Aura"
##         - Player ke around 5 second tak glowing green aura banti hai
##         - Har second 5 HP wapas aata hai  (5 sec me total +25 HP)
##         - Ability use karne ke baad 30 second ka cooldown
##    3. Simple Health system (max_hp, take_damage, heal)
##
## ----------------------------------------------------------------------------
##  SCENE SETUP  (scene tree aisa hona chahiye):
##
##      CharacterBody3D          <- ye script is par lagao
##      ├── CollisionShape3D     (CapsuleShape3D, height ~1.8, radius ~0.4)
##      ├── Head (Node3D)        position = (0, 1.6, 0)   <- camera ki jagah
##      │   └── Camera3D
##      └── MeshInstance3D       (optional: character ka body/dummy mesh)
##
##  "Head" node optional hai -- agar nahi mila to script crash nahi karega,
##  bas mouse-look (camera ghumana) skip ho jayega.
##
##  Aura ka sphere aur light script khud bana leta hai, alag se kuch add
##  karne ki zaroorat nahi.
##
## ----------------------------------------------------------------------------
##  INPUT MAP  (Project > Project Settings > Input Map me ye actions banao):
##
##      move_forward  -> W
##      move_back     -> S
##      move_left     -> A
##      move_right    -> D
##      sprint        -> Shift
##      jump          -> Space
##      crouch        -> Ctrl  (ya C)   [toggle: dabao = crouch, phir dabao = khade]
##      ability       -> Q     (ya F)
##
##  (Mobile par yehi actions touch joystick/buttons se feed kar do.)
##
## ----------------------------------------------------------------------------
##  TEST KAISE KARE:
##    1. Scene chalao -> WASD se chalo, Shift se sprint, Space se jump,
##       Ctrl se crouch.
##    2. "T" dabao -> 20 damage (heal test karne ke liye).
##    3. "Q" dabao -> aura on, HP har second +5. 30 sec tak dubara on nahi hogi.
##
##  HUD banana ho to signals connect karo: health_changed, ability_state_changed
## ============================================================================


# ---------------------------------------------------------------------------
# 1. SIGNALS  (HUD / lobby UI ko update karne ke liye)
# ---------------------------------------------------------------------------
signal health_changed(current_hp: int, max_hp: int)          # HP badle to
signal ability_state_changed(is_active: bool, cooldown_left: float)  # cooldown bar ke liye
signal died                                                   # HP 0 hote hi


# ---------------------------------------------------------------------------
# 2. SETTINGS  (Inspector me tweak kar sakte ho)
# ---------------------------------------------------------------------------
@export_group("Movement")
@export var walk_speed: float = 4.5
@export var sprint_speed: float = 7.5
@export var crouch_speed: float = 2.2
@export var jump_velocity: float = 5.5
@export var acceleration: float = 12.0      # zameen par kitni jaldi speed pakde
@export var air_control: float = 3.0        # hawa me kitna control
@export var mouse_sensitivity: float = 0.0025
@export var use_mouse_look: bool = true   # false = third-person (web/mobile) style, mouse lock band

@export_group("Crouch")
@export var crouch_head_offset: float = 0.6  # crouch me camera kitna neeche

@export_group("Health")
@export var max_hp: int = 100
@export var debug_damage_key: bool = true    # T key se test damage

@export_group("Ability - Healing Aura")
@export var heal_per_second: float = 5.0
@export var aura_duration: float = 5.0
@export var ability_cooldown: float = 30.0
@export var aura_radius: float = 2.2
@export var aura_color: Color = Color(0.25, 1.0, 0.45)   # glowing green


# ---------------------------------------------------------------------------
# 3. NODE REFS  (scene se automatic mil jaate hain)
# ---------------------------------------------------------------------------
var head: Node3D = null   # _ready me "Head" node milta hai (ya subclass pehle de deta hai)


# ---------------------------------------------------------------------------
# 4. STATE  (andar ka hisaab)
# ---------------------------------------------------------------------------
var hp: float = 0.0
var is_crouching: bool = false
var is_sprinting: bool = false

var _aura_time_left: float = 0.0    # aura kitni der aur chalegi
var _cooldown_left: float = 0.0     # cooldown kitna bacha hai
var _aura_elapsed: float = 0.0      # aura kitni der se on hai (pulse ke liye)

var _head_stand_y: float = 1.6      # Head ki normal height (crouch ke baad wapas isi par)
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

var aura_root: Node3D               # aura ka pura group (sphere + light)


# ---------------------------------------------------------------------------
# 5. START
# ---------------------------------------------------------------------------
func _ready() -> void:
	hp = float(max_hp)

	if head == null:
		head = get_node_or_null("Head") as Node3D
	if head:
		_head_stand_y = head.position.y

	_build_aura()   # glowing aura ek baar bana lo, baad me sirf on/off karna hai

	# FPS style: mouse lock (third-person mode me iski zaroorat nahi)
	if use_mouse_look:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Aura ka glowing sphere + green light script hi bana deta hai.
func _build_aura() -> void:
	aura_root = Node3D.new()
	aura_root.name = "HealingAura"
	aura_root.position = Vector3(0.0, 1.0, 0.0)   # player ke pet/chest ke aas-paas
	aura_root.visible = false
	add_child(aura_root)

	# --- Glowing sphere ---
	var sphere := SphereMesh.new()
	sphere.radius = aura_radius
	sphere.height = aura_radius * 2.0
	sphere.radial_segments = 32
	sphere.rings = 16

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # roshni se affect na ho
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(aura_color.r, aura_color.g, aura_color.b, 0.22)
	mat.emission_enabled = true
	mat.emission = aura_color
	mat.emission_energy_multiplier = 2.5                       # glow ki taakat
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED               # andar se bhi dikhe
	sphere.material = mat

	var mesh := MeshInstance3D.new()
	mesh.mesh = sphere
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aura_root.add_child(mesh)

	# --- Green light jo aas-paas roshan karegi ---
	var light := OmniLight3D.new()
	light.light_color = aura_color
	light.light_energy = 3.0
	light.omni_range = aura_radius * 2.0
	aura_root.add_child(light)


# ---------------------------------------------------------------------------
# 6. INPUT  (mouse look + test key)
# ---------------------------------------------------------------------------
func _unhandled_input(event: InputEvent) -> void:
	if use_mouse_look:
		# Mouse se ghumna
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if head:
				rotate_y(-event.relative.x * mouse_sensitivity)                  # left/right
				head.rotate_x(-event.relative.y * mouse_sensitivity)             # up/down
				head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))

		# Esc se mouse free, phir left-click se wapas lock
		if event.is_action_pressed("ui_cancel"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Testing ke liye: T dabao -> 20 damage (heal check karne ke liye)
	if debug_damage_key and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_T:
			take_damage(20.0)


# ---------------------------------------------------------------------------
# 7. PHYSICS  (movement ka main loop)
# ---------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	# --- Gravity ---
	if not is_on_floor():
		velocity.y -= _gravity * delta

	# --- Crouch toggle ---
	if Input.is_action_just_pressed("crouch"):
		is_crouching = not is_crouching

	# --- Jump (crouch me jump nahi, pehle khade ho) ---
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = jump_velocity

	# --- Sprint: sirf zameen par, khade hoke, aage badhte hue ---
	is_sprinting = (
		Input.is_action_pressed("sprint")
		and is_on_floor()
		and not is_crouching
		and Input.is_action_pressed("move_forward")
	)

	# --- Kitni speed milegi ---
	var speed := walk_speed
	if is_crouching:
		speed = crouch_speed
	elif is_sprinting:
		speed = sprint_speed

	# --- Input se direction nikaalo (player ke apne aage-peeche ke hisaab se) ---
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	# --- Smooth speed (turant full speed nahi, thoda accelerate hota hai) ---
	var target := direction * speed
	var accel := acceleration if is_on_floor() else air_control
	velocity.x = move_toward(velocity.x, target.x, accel * delta)
	velocity.z = move_toward(velocity.z, target.z, accel * delta)

	move_and_slide()

	_update_crouch_view(delta)

	# --- Ability ka button ---
	if Input.is_action_just_pressed("ability"):
		try_use_ability()

	_tick_ability(delta)


## Crouch hone par camera neeche, khade hone par wapas upar.
func _update_crouch_view(delta: float) -> void:
	if head == null:
		return
	var target_y := _head_stand_y - (crouch_head_offset if is_crouching else 0.0)
	head.position.y = lerpf(head.position.y, target_y, 10.0 * delta)


# ---------------------------------------------------------------------------
# 8. ABILITY  --  Healing Aura
# ---------------------------------------------------------------------------

## Button dabane par ye call karo (ya keyboard "ability" se automatic).
## return: true = ability chalu ho gayi, false = cooldown me hai / mar chuke ho
func try_use_ability() -> bool:
	if _cooldown_left > 0.0 or _aura_time_left > 0.0:
		return false
	if hp <= 0.0:
		return false

	_start_aura()
	return true


func _start_aura() -> void:
	_aura_time_left = aura_duration
	_cooldown_left = ability_cooldown     # cooldown abhi se count hoga
	_aura_elapsed = 0.0

	if aura_root:
		aura_root.visible = true
		aura_root.scale = Vector3.ONE * 0.3   # chhota se shuru, phir phool jayega

	ability_state_changed.emit(true, _cooldown_left)


func _end_aura() -> void:
	if aura_root:
		aura_root.visible = false
	ability_state_changed.emit(false, _cooldown_left)


## Har frame: cooldown ghatao, aura chalti rahe to HP badhao.
func _tick_ability(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(0.0, _cooldown_left - delta)
		ability_state_changed.emit(_aura_time_left > 0.0, _cooldown_left)

	if _aura_time_left > 0.0:
		_aura_time_left = maxf(0.0, _aura_time_left - delta)
		_heal(heal_per_second * delta)          # 5 HP per second

		if _aura_time_left <= 0.0:
			_end_aura()


## Aura ka halka sa pulse / glow animation.
func _process(delta: float) -> void:
	if _aura_time_left <= 0.0 or aura_root == null:
		return

	_aura_elapsed += delta
	var grow := clampf(_aura_elapsed / 0.25, 0.0, 1.0)        # shuru me pop effect
	var pulse := 1.0 + 0.07 * sin(_aura_elapsed * 6.0)         # dhadakta hua glow
	aura_root.scale = Vector3.ONE * grow * pulse


# ---------------------------------------------------------------------------
# 9. HEALTH
# ---------------------------------------------------------------------------

## HP badhao (aura isi ko har second call karti hai).
func _heal(amount: float) -> void:
	if amount <= 0.0 or hp >= float(max_hp):
		return
	hp = minf(float(max_hp), hp + amount)
	health_changed.emit(int(round(hp)), max_hp)


## Bahar se damage dene ke liye (dushman ki bullet, zone damage, etc.).
func take_damage(amount: float) -> void:
	if amount <= 0.0 or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	health_changed.emit(int(round(hp)), max_hp)

	if hp <= 0.0:
		_aura_time_left = 0.0
		_end_aura()
		died.emit()


# ---------------------------------------------------------------------------
# 10. HUD KE LIYE CHHOTE HELPERS
# ---------------------------------------------------------------------------
func is_aura_active() -> bool:
	return _aura_time_left > 0.0

func get_cooldown_left() -> float:
	return _cooldown_left

## 0.0 = ready, 1.0 = abhi-abhi use hui (cooldown bar bharne ke liye).
func get_cooldown_ratio() -> float:
	if ability_cooldown <= 0.0:
		return 0.0
	return clampf(_cooldown_left / ability_cooldown, 0.0, 1.0)
