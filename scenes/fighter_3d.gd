extends Node3D
class_name Fighter3D

signal stats_changed(fighter_id: int, hp: float, energy: float)
signal action_performed(fighter_id: int, action_name: String)

@export var fighter_id: int = 1
@export var fighter_name: String = "طارق"
@export var fighting_style: String = "ملاكمة ومصارعة"
@export var robe_color: Color = Color(0.08, 0.42, 0.30)
@export var trim_color: Color = Color(0.92, 0.72, 0.20)
@export var pants_color: Color = Color(0.15, 0.18, 0.22)
@export var skin_color: Color = Color(0.82, 0.65, 0.50)
@export var hair_color: Color = Color(0.10, 0.09, 0.08)
@export var has_beard: bool = true

var max_hp: float = 100.0
var hp: float = 100.0
var energy: float = 0.0

var move_speed: float = 4.6
var sidestep_speed: float = 4.2
var gravity: float = 22.0
var jump_velocity: float = 8.5
var vel_y: float = 0.0
var is_grounded: bool = true
var facing_sign: float = 1.0

var state: String = "idle"
var state_timer: float = 0.0
var anim_time: float = 0.0

# Input state (set by TouchHUD or AI)
var input_x: float = 0.0
var input_z: float = 0.0
var want_jump: bool = false
var want_crouch: bool = false
var want_guard: bool = false

# Articulated 3D Rig Nodes
var rig_root: Node3D
var torso: Node3D
var head: Node3D
var left_arm: Node3D
var left_forearm: Node3D
var right_arm: Node3D
var right_forearm: Node3D
var left_leg: Node3D
var right_leg: Node3D

var opponent: Fighter3D = null

func _ready() -> void:
	_build_3d_model()
	emit_signal("stats_changed", fighter_id, hp, energy)

func _make_mat(col: Color, rough: float = 0.75) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, col: Color, node_name: String = "Part") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _make_mat(col)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _add_sphere(parent: Node3D, radius: float, pos: Vector3, col: Color, node_name: String = "Sphere") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	mi.mesh = sm
	mi.material_override = _make_mat(col, 0.65)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _build_3d_model() -> void:
	rig_root = Node3D.new()
	rig_root.name = "RigRoot"
	add_child(rig_root)

	# Torso pivot at hip height (y = 0.95)
	torso = Node3D.new()
	torso.position = Vector3(0, 0.95, 0)
	rig_root.add_child(torso)

	# Loose modest fighting robe / gi (covers torso & upper thighs)
	_add_box(torso, Vector3(0.54, 0.68, 0.34), Vector3(0, 0.32, 0), robe_color, "RobeTorso")
	_add_box(torso, Vector3(0.58, 0.10, 0.38), Vector3(0, 0.02, 0), trim_color, "Belt")
	_add_box(torso, Vector3(0.56, 0.24, 0.36), Vector3(0, -0.10, 0), robe_color, "RobeSkirt")

	# Head pivot (visible face, eyes, eyebrows, nose, hair, beard)
	head = Node3D.new()
	head.position = Vector3(0, 0.74, 0)
	torso.add_child(head)
	_add_sphere(head, 0.21, Vector3(0, 0.14, 0), skin_color, "HeadMesh")
	# Hair cap
	_add_box(head, Vector3(0.36, 0.14, 0.36), Vector3(0, 0.27, -0.02), hair_color, "Hair")
	# Eyes (facing +X by default)
	_add_box(head, Vector3(0.05, 0.04, 0.05), Vector3(0.18, 0.16, -0.07), Color(0.08, 0.08, 0.10), "EyeL")
	_add_box(head, Vector3(0.05, 0.04, 0.05), Vector3(0.18, 0.16, 0.07), Color(0.08, 0.08, 0.10), "EyeR")
	# Eyebrows
	_add_box(head, Vector3(0.04, 0.02, 0.07), Vector3(0.18, 0.21, -0.07), hair_color, "BrowL")
	_add_box(head, Vector3(0.04, 0.02, 0.07), Vector3(0.18, 0.21, 0.07), hair_color, "BrowR")
	# Nose
	_add_box(head, Vector3(0.07, 0.05, 0.04), Vector3(0.21, 0.12, 0), skin_color.darkened(0.08), "Nose")
	if has_beard:
		_add_box(head, Vector3(0.16, 0.12, 0.26), Vector3(0.11, 0.02, 0), hair_color, "Beard")

	# Left Arm (loose sleeves)
	left_arm = Node3D.new()
	left_arm.position = Vector3(0.04, 0.56, -0.30)
	torso.add_child(left_arm)
	_add_box(left_arm, Vector3(0.20, 0.34, 0.20), Vector3(0, -0.15, 0), robe_color, "LeftSleeve")
	left_forearm = Node3D.new()
	left_forearm.position = Vector3(0, -0.32, 0)
	left_arm.add_child(left_forearm)
	_add_box(left_forearm, Vector3(0.15, 0.30, 0.15), Vector3(0.08, -0.12, 0), skin_color, "LeftForearm")
	_add_sphere(left_forearm, 0.09, Vector3(0.14, -0.26, 0), trim_color, "LeftGlove")

	# Right Arm (loose sleeves)
	right_arm = Node3D.new()
	right_arm.position = Vector3(0.04, 0.56, 0.30)
	torso.add_child(right_arm)
	_add_box(right_arm, Vector3(0.20, 0.34, 0.20), Vector3(0, -0.15, 0), robe_color, "RightSleeve")
	right_forearm = Node3D.new()
	right_forearm.position = Vector3(0, -0.32, 0)
	right_arm.add_child(right_forearm)
	_add_box(right_forearm, Vector3(0.15, 0.30, 0.15), Vector3(0.08, -0.12, 0), skin_color, "RightForearm")
	_add_sphere(right_forearm, 0.09, Vector3(0.14, -0.26, 0), trim_color, "RightGlove")

	# Left & Right Legs (wide loose trousers)
	left_leg = Node3D.new()
	left_leg.position = Vector3(0, 0.90, -0.14)
	rig_root.add_child(left_leg)
	_add_box(left_leg, Vector3(0.24, 0.78, 0.24), Vector3(0, -0.40, 0), pants_color, "LeftTrouser")
	_add_box(left_leg, Vector3(0.30, 0.12, 0.22), Vector3(0.04, -0.84, 0), Color(0.12, 0.12, 0.14), "LeftBoot")

	right_leg = Node3D.new()
	right_leg.position = Vector3(0, 0.90, 0.14)
	rig_root.add_child(right_leg)
	_add_box(right_leg, Vector3(0.24, 0.78, 0.24), Vector3(0, -0.40, 0), pants_color, "RightTrouser")
	_add_box(right_leg, Vector3(0.30, 0.12, 0.22), Vector3(0.04, -0.84, 0), Color(0.12, 0.12, 0.14), "RightBoot")

func reset_for_round(spawn_pos: Vector3) -> void:
	position = spawn_pos
	hp = max_hp
	energy = 0.0
	vel_y = 0.0
	is_grounded = true
	state = "idle"
	state_timer = 0.0
	emit_signal("stats_changed", fighter_id, hp, energy)

func trigger_action(action_name: String) -> void:
	if state in ["victory", "ko"]:
		return
	if state_timer > 0.0 and state in ["punch", "kick", "special", "grapple_a", "grapple_b", "finisher", "dodge"]:
		return

	if action_name == "finisher" and energy < 100.0:
		action_name = "special"

	state = action_name
	match action_name:
		"punch":
			state_timer = 0.28
			_add_energy(10.0)
		"kick":
			state_timer = 0.36
			_add_energy(14.0)
		"special":
			state_timer = 0.48
			_add_energy(18.0)
		"grapple_a":
			state_timer = 0.60
			_add_energy(20.0)
		"grapple_b":
			state_timer = 0.65
			_add_energy(22.0)
		"dodge":
			state_timer = 0.32
			position.z = clamp(position.z + (1.1 if position.z <= 0 else -1.1), -3.8, 3.8)
		"finisher":
			state_timer = 0.85
			energy = 0.0
			emit_signal("stats_changed", fighter_id, hp, energy)
		_:
			state_timer = 0.25

	emit_signal("action_performed", fighter_id, action_name)

func _add_energy(amount: float) -> void:
	energy = min(100.0, energy + amount)
	emit_signal("stats_changed", fighter_id, hp, energy)

func play_victory_pose() -> void:
	state = "victory"
	state_timer = 999.0

func _physics_process(delta: float) -> void:
	anim_time += delta

	# Face opponent when grounded & not in victory
	if opponent and state != "victory":
		var dx := opponent.position.x - position.x
		facing_sign = 1.0 if dx >= 0.0 else -1.0
		rig_root.rotation.y = 0.0 if facing_sign > 0.0 else PI

	# State timer
	if state_timer > 0.0 and state != "victory":
		state_timer -= delta
		if state_timer <= 0.0:
			state = "idle"

	# Movement (allowed in idle / walk / crouch / guard)
	if state in ["idle", "walk", "crouch", "guard"]:
		if want_guard:
			state = "guard"
			_add_energy(6.0 * delta)
		elif want_crouch:
			state = "crouch"
		elif abs(input_x) > 0.05 or abs(input_z) > 0.05:
			state = "walk"
			position.x += input_x * move_speed * delta
			position.z += input_z * sidestep_speed * delta
		else:
			state = "idle"

		if want_jump and is_grounded:
			vel_y = jump_velocity
			is_grounded = false
			want_jump = false

	# Gravity & Arena Bounds
	if not is_grounded:
		vel_y -= gravity * delta
		position.y += vel_y * delta
		if position.y <= 0.0:
			position.y = 0.0
			vel_y = 0.0
			is_grounded = true

	position.x = clamp(position.x, -6.8, 6.8)
	position.z = clamp(position.z, -3.8, 3.8)

	_animate_rig(delta)

func _animate_rig(_delta: float) -> void:
	# Reset base transforms smoothly
	var bob := sin(anim_time * 5.0) * 0.03
	torso.position.y = 0.95 + bob
	torso.rotation = Vector3.ZERO
	left_arm.rotation = Vector3(-0.35, 0, -0.20)
	right_arm.rotation = Vector3(-0.35, 0, 0.20)
	left_forearm.rotation = Vector3(-0.85, 0, 0)
	right_forearm.rotation = Vector3(-0.85, 0, 0)
	left_leg.rotation = Vector3.ZERO
	right_leg.rotation = Vector3.ZERO

	match state:
		"walk":
			var sw := sin(anim_time * 12.0) * 0.45
			left_leg.rotation.z = sw
			right_leg.rotation.z = -sw
			left_arm.rotation.z = -sw * 0.5
			right_arm.rotation.z = sw * 0.5
		"crouch":
			torso.position.y = 0.65
			left_leg.rotation.z = 0.55
			right_leg.rotation.z = -0.35
		"guard":
			torso.position.y = 0.88
			left_arm.rotation = Vector3(0, 0.4, 1.1)
			right_arm.rotation = Vector3(0, -0.4, 1.1)
			left_forearm.rotation = Vector3(0, 0, 1.4)
			right_forearm.rotation = Vector3(0, 0, 1.4)
		"punch":
			torso.rotation.y = 0.35
			right_arm.rotation = Vector3(0, 0, 1.45)
			right_forearm.rotation = Vector3.ZERO
		"kick":
			torso.rotation.z = 0.25
			right_leg.rotation = Vector3(0, 0, 1.45)
		"special":
			torso.rotation.y = sin(anim_time * 24.0) * 0.5
			left_arm.rotation = Vector3(0, 0, 1.55)
			right_arm.rotation = Vector3(0, 0, 1.55)
			left_forearm.rotation = Vector3.ZERO
			right_forearm.rotation = Vector3.ZERO
		"grapple_a", "grapple_b":
			torso.rotation.z = -0.35
			left_arm.rotation = Vector3(0.3, 0, 1.3)
			right_arm.rotation = Vector3(-0.3, 0, 1.3)
		"finisher":
			torso.position.y = 1.15
			torso.rotation.z = -0.25
			left_arm.rotation = Vector3(0, 0, 2.2)
			right_arm.rotation = Vector3(0, 0, 2.2)
			right_leg.rotation = Vector3(0, 0, 1.2)
		"victory":
			torso.position.y = 0.98 + abs(sin(anim_time * 4.0)) * 0.08
			left_arm.rotation = Vector3(0, 0, 2.4 + sin(anim_time * 4.0) * 0.2)
			right_arm.rotation = Vector3(0, 0, 2.4 - sin(anim_time * 4.0) * 0.2)
			left_forearm.rotation = Vector3.ZERO
			right_forearm.rotation = Vector3.ZERO
