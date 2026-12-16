extends Node3D

const ROUND_DURATION := 30.0

var cam: Camera3D
var p1: Node3D
var p2: Node3D
var hud: CanvasLayer
var dbg_lbl: Label

var current_round: int = 1
var round_time_left: float = ROUND_DURATION
var p1_wins: int = 0
var p2_wins: int = 0
var match_over: bool = false
var banner_timer: float = 1.6
var banner_text: String = "الجولة 1 — قاتل!"
var ready_ok: bool = false

func _ready() -> void:
	_show_debug_box("1. ArenaMain started")
	_build_environment()
	_build_3d_arena()
	_show_debug_box("2. Arena 3D OK")

	var f_script = load("res://scripts/fighter_3d.gd")
	if f_script == null:
		_show_debug_box("ERROR: fighter_3d.gd failed!")
		return
	var h_script = load("res://scripts/touch_hud.gd")
	if h_script == null:
		_show_debug_box("ERROR: touch_hud.gd failed!")
		return

	_spawn_fighters(f_script)
	_setup_camera()
	_setup_hud(h_script)
	_start_round(1)
	ready_ok = true
	_show_debug_box("3. Game Running!")

func _show_debug_box(msg: String) -> void:
	if not dbg_lbl:
		var cl := CanvasLayer.new()
		cl.layer = 100
		add_child(cl)
		var bg := ColorRect.new()
		bg.color = Color(0.05, 0.35, 0.15, 0.92)
		bg.position = Vector2(20, 140)
		bg.size = Vector2(420, 50)
		cl.add_child(bg)
		dbg_lbl = Label.new()
		dbg_lbl.position = Vector2(12, 10)
		dbg_lbl.add_theme_font_size_override("font_size", 22)
		bg.add_child(dbg_lbl)
	dbg_lbl.text = msg

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.11, 0.14, 0.22)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.70, 0.80)
	env.ambient_light_energy = 1.0
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = false
	add_child(sun)

func _make_box_mesh(size: Vector3, pos: Vector3, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.85
	mi.material_override = mat
	mi.position = pos
	add_child(mi)

func _build_3d_arena() -> void:
	_make_box_mesh(Vector3(16.0, 0.6, 10.0), Vector3(0, -0.3, 0), Color(0.24, 0.26, 0.30))
	_make_box_mesh(Vector3(14.8, 0.05, 8.8), Vector3(0, 0.02, 0), Color(0.38, 0.32, 0.25))
	_make_box_mesh(Vector3(4.0, 0.06, 4.0), Vector3(0, 0.025, 0), Color(0.45, 0.38, 0.28))

	for sx in [-7.6, 7.6]:
		for sz in [-4.6, 4.6]:
			_make_box_mesh(Vector3(0.7, 3.2, 0.7), Vector3(sx, 1.6, sz), Color(0.32, 0.34, 0.38))
			_make_box_mesh(Vector3(0.9, 0.3, 0.9), Vector3(sx, 3.25, sz), Color(0.75, 0.58, 0.20))

func _spawn_fighters(f_script) -> void:
	p1 = f_script.new()
	p1.fighter_id = 1
	p1.fighter_name = "طارق"
	p1.robe_color = Color(0.08, 0.45, 0.32)
	p1.trim_color = Color(0.95, 0.75, 0.20)
	p1.hair_color = Color(0.10, 0.09, 0.08)
	p1.has_beard = true
	add_child(p1)

	p2 = f_script.new()
	p2.fighter_id = 2
	p2.fighter_name = "كريم"
	p2.robe_color = Color(0.14, 0.24, 0.52)
	p2.trim_color = Color(0.85, 0.88, 0.92)
	p2.skin_color = Color(0.76, 0.58, 0.44)
	p2.hair_color = Color(0.22, 0.14, 0.10)
	p2.has_beard = false
	add_child(p2)

	p1.opponent = p2
	p2.opponent = p1

func _setup_camera() -> void:
	cam = Camera3D.new()
	cam.fov = 48.0
	cam.position = Vector3(0, 3.0, 8.8)
	add_child(cam)
	cam.current = true
	cam.look_at(Vector3(0, 1.2, 0), Vector3.UP)

func _setup_hud(h_script) -> void:
	hud = h_script.new()
	add_child(hud)
	hud.player = p1
	p1.stats_changed.connect(hud.update_fighter_stats)
	p2.stats_changed.connect(hud.update_fighter_stats)
	hud.restart_requested.connect(_restart_match)

func _restart_match() -> void:
	p1_wins = 0
	p2_wins = 0
	match_over = false
	_start_round(1)

func _start_round(round_num: int) -> void:
	current_round = round_num
	round_time_left = ROUND_DURATION
	p1.reset_for_round(Vector3(-2.6, 0, 0))
	p2.reset_for_round(Vector3(2.6, 0, 0))
	banner_text = "الجولة %d — قاتل!" % current_round
	banner_timer = 1.6
	hud.update_round_hud(current_round, round_time_left, p1_wins, p2_wins, banner_text)

func _process(delta: float) -> void:
	if not ready_ok:
		return
	var mid := (p1.position + p2.position) * 0.5
	var dist := p1.position.distance_to(p2.position)
	var target_z := clampf(5.8 + dist * 0.65, 6.2, 11.2)
	var target_pos := Vector3(mid.x, 2.7 + mid.y * 0.4, mid.z + target_z)
	cam.position = cam.position.lerp(target_pos, clampf(delta * 5.0, 0.0, 1.0))
	cam.look_at(Vector3(mid.x, 1.25 + mid.y * 0.3, mid.z), Vector3.UP)

	if match_over:
		hud.update_round_hud(current_round, 0.0, p1_wins, p2_wins, banner_text)
		return

	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0:
			banner_text = ""

	round_time_left = maxf(0.0, round_time_left - delta)
	if round_time_left <= 0.0:
		_finish_round_by_timeout()
	else:
		hud.update_round_hud(current_round, round_time_left, p1_wins, p2_wins, banner_text)

func _finish_round_by_timeout() -> void:
	if p1.hp >= p2.hp:
		p1_wins += 1
	else:
		p2_wins += 1

	if p1_wins >= 2:
		match_over = true
		banner_text = "الفائز: %s (%d - %d)" % [p1.fighter_name, p1_wins, p2_wins]
		p1.play_victory_pose()
	elif p2_wins >= 2:
		match_over = true
		banner_text = "الفائز: %s (%d - %d)" % [p2.fighter_name, p2_wins, p1_wins]
		p2.play_victory_pose()
	else:
		_start_round(current_round + 1)
