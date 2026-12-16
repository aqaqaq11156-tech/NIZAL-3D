extends CanvasLayer

signal restart_requested()
signal test_round_win_requested(winner_id: int)

var player: Node3D = null

var p1_hp_bar: ProgressBar
var p1_en_bar: ProgressBar
var p2_hp_bar: ProgressBar
var p2_en_bar: ProgressBar
var timer_lbl: Label
var round_lbl: Label
var banner_lbl: Label
var combo_hint_lbl: Label
var p1_dots: Array[ColorRect] = []
var p2_dots: Array[ColorRect] = []

var held := {
	"fwd": false,
	"back": false,
	"up": false,
	"down": false,
	"guard": false
}

func _ready() -> void:
	_build_ui()

func _make_btn(text: String, bg: Color, min_sz: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_sz
	b.add_theme_font_size_override("font_size", 18)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(1, 1, 1, 0.35)
	b.add_theme_stylebox_override("normal", sb)
	var sbp := sb.duplicate()
	sbp.bg_color = bg.lightened(0.22)
	b.add_theme_stylebox_override("pressed", sbp)
	b.focus_mode = Control.FOCUS_NONE
	return b

func _build_ui() -> void:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Top Bar
	var top_panel := PanelContainer.new()
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.06, 0.09, 0.16, 0.82)
	psb.corner_radius_top_left = 14
	psb.corner_radius_top_right = 14
	psb.corner_radius_bottom_left = 14
	psb.corner_radius_bottom_right = 14
	top_panel.add_theme_stylebox_override("panel", psb)
	root.add_child(top_panel)
	top_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_panel.offset_left = 16
	top_panel.offset_right = -16
	top_panel.offset_top = 12
	top_panel.offset_bottom = 112

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	top_panel.add_child(hbox)

	# P1 Side
	var p1_box := VBoxContainer.new()
	p1_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(p1_box)
	var p1_title := Label.new()
	p1_title.text = "طارق (اللاعب)"
	p1_title.add_theme_font_size_override("font_size", 16)
	p1_box.add_child(p1_title)
	p1_hp_bar = ProgressBar.new()
	p1_hp_bar.max_value = 100
	p1_hp_bar.value = 100
	p1_hp_bar.custom_minimum_size = Vector2(0, 22)
	p1_hp_bar.modulate = Color(0.15, 0.85, 0.45)
	p1_box.add_child(p1_hp_bar)
	p1_en_bar = ProgressBar.new()
	p1_en_bar.max_value = 100
	p1_en_bar.value = 0
	p1_en_bar.custom_minimum_size = Vector2(0, 12)
	p1_en_bar.modulate = Color(0.95, 0.75, 0.15)
	p1_box.add_child(p1_en_bar)
	var p1_dots_row := HBoxContainer.new()
	p1_box.add_child(p1_dots_row)
	for i in 2:
		var d := ColorRect.new()
		d.custom_minimum_size = Vector2(18, 10)
		d.color = Color(0.3, 0.35, 0.42)
		p1_dots_row.add_child(d)
		p1_dots.append(d)

	# Center Timer & Round
	var mid_box := VBoxContainer.new()
	mid_box.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_box.custom_minimum_size = Vector2(130, 0)
	hbox.add_child(mid_box)
	round_lbl = Label.new()
	round_lbl.text = "الجولة 1"
	round_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	round_lbl.add_theme_font_size_override("font_size", 15)
	mid_box.add_child(round_lbl)
	timer_lbl = Label.new()
	timer_lbl.text = "30"
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_lbl.add_theme_font_size_override("font_size", 32)
	timer_lbl.modulate = Color(0.98, 0.82, 0.25)
	mid_box.add_child(timer_lbl)

	# P2 Side
	var p2_box := VBoxContainer.new()
	p2_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(p2_box)
	var p2_title := Label.new()
	p2_title.text = "كريم (الخصم)"
	p2_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p2_title.add_theme_font_size_override("font_size", 16)
	p2_box.add_child(p2_title)
	p2_hp_bar = ProgressBar.new()
	p2_hp_bar.max_value = 100
	p2_hp_bar.value = 100
	p2_hp_bar.custom_minimum_size = Vector2(0, 22)
	p2_hp_bar.modulate = Color(0.92, 0.30, 0.32)
	p2_box.add_child(p2_hp_bar)
	p2_en_bar = ProgressBar.new()
	p2_en_bar.max_value = 100
	p2_en_bar.value = 0
	p2_en_bar.custom_minimum_size = Vector2(0, 12)
	p2_en_bar.modulate = Color(0.95, 0.75, 0.15)
	p2_box.add_child(p2_en_bar)
	var p2_dots_row := HBoxContainer.new()
	p2_dots_row.alignment = BoxContainer.ALIGNMENT_END
	p2_box.add_child(p2_dots_row)
	for i in 2:
		var d := ColorRect.new()
		d.custom_minimum_size = Vector2(18, 10)
		d.color = Color(0.3, 0.35, 0.42)
		p2_dots_row.add_child(d)
		p2_dots.append(d)

	# Center Banner & Hint
	banner_lbl = Label.new()
	root.add_child(banner_lbl)
	banner_lbl.set_anchors_preset(Control.PRESET_CENTER)
	banner_lbl.offset_left = -260
	banner_lbl.offset_right = 260
	banner_lbl.offset_top = -120
	banner_lbl.offset_bottom = -40
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_size_override("font_size", 34)
	banner_lbl.modulate = Color(1, 0.9, 0.35)

	combo_hint_lbl = Label.new()
	root.add_child(combo_hint_lbl)
	combo_hint_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	combo_hint_lbl.offset_bottom = -10
	combo_hint_lbl.offset_top = -36
	combo_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_hint_lbl.text = "تحرك جانباً 3D: دفاع + ▲/▼ | مسكة 1: أمام + خاصة | مسكة 2: دفاع + لكم"
	combo_hint_lbl.add_theme_font_size_override("font_size", 14)
	combo_hint_lbl.modulate = Color(0.9, 0.95, 1.0, 0.85)

	# Restart Button
	var restart_btn := _make_btn("إعادة", Color(0.22, 0.28, 0.38, 0.88), Vector2(88, 36))
	root.add_child(restart_btn)
	restart_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	restart_btn.offset_left = 18
	restart_btn.offset_top = 122
	restart_btn.pressed.connect(_on_restart_pressed)

	# LEFT HAND: 4 Movement Buttons
	var move_grid := GridContainer.new()
	move_grid.columns = 3
	move_grid.add_theme_constant_override("h_separation", 8)
	move_grid.add_theme_constant_override("v_separation", 8)
	root.add_child(move_grid)
	move_grid.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	move_grid.offset_left = 24
	move_grid.offset_bottom = -44
	move_grid.offset_top = -244
	move_grid.offset_right = 280

	move_grid.add_child(Control.new())
	var btn_up := _make_btn("▲\nصعود", Color(0.14, 0.30, 0.48, 0.88), Vector2(76, 68))
	move_grid.add_child(btn_up)
	move_grid.add_child(Control.new())

	var btn_back := _make_btn("◀\nخلف", Color(0.14, 0.30, 0.48, 0.88), Vector2(76, 68))
	move_grid.add_child(btn_back)
	var btn_down := _make_btn("▼\nنزول", Color(0.14, 0.30, 0.48, 0.88), Vector2(76, 68))
	move_grid.add_child(btn_down)
	var btn_fwd := _make_btn("▶\nأمام", Color(0.14, 0.30, 0.48, 0.88), Vector2(76, 68))
	move_grid.add_child(btn_fwd)

	# RIGHT HAND: 4 Combat Buttons
	var act_grid := GridContainer.new()
	act_grid.columns = 2
	act_grid.add_theme_constant_override("h_separation", 12)
	act_grid.add_theme_constant_override("v_separation", 12)
	root.add_child(act_grid)
	act_grid.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	act_grid.offset_right = -24
	act_grid.offset_left = -220
	act_grid.offset_bottom = -44
	act_grid.offset_top = -220

	var btn_punch := _make_btn("لكم", Color(0.80, 0.36, 0.14, 0.90), Vector2(88, 76))
	var btn_kick := _make_btn("ركل", Color(0.75, 0.16, 0.24, 0.90), Vector2(88, 76))
	var btn_guard := _make_btn("دفاع", Color(0.12, 0.52, 0.42, 0.90), Vector2(88, 76))
	var btn_spec := _make_btn("خاصة", Color(0.55, 0.22, 0.72, 0.90), Vector2(88, 76))
	act_grid.add_child(btn_punch)
	act_grid.add_child(btn_kick)
	act_grid.add_child(btn_guard)
	act_grid.add_child(btn_spec)

	# Connect signals to named methods
	btn_fwd.button_down.connect(_on_fwd_down)
	btn_fwd.button_up.connect(_on_fwd_up)
	btn_back.button_down.connect(_on_back_down)
	btn_back.button_up.connect(_on_back_up)
	btn_up.button_down.connect(_on_up_down)
	btn_up.button_up.connect(_on_up_up)
	btn_down.button_down.connect(_on_down_down)
	btn_down.button_up.connect(_on_down_up)
	btn_guard.button_down.connect(_on_guard_down)
	btn_guard.button_up.connect(_on_guard_up)
	btn_punch.pressed.connect(_on_punch_pressed)
	btn_kick.pressed.connect(_on_kick_pressed)
	btn_spec.pressed.connect(_on_spec_pressed)

func _on_restart_pressed() -> void:
	emit_signal("restart_requested")

func _on_fwd_down() -> void:
	held["fwd"] = true

func _on_fwd_up() -> void:
	held["fwd"] = false

func _on_back_down() -> void:
	held["back"] = true

func _on_back_up() -> void:
	held["back"] = false

func _on_up_down() -> void:
	held["up"] = true
	if player:
		if held["guard"]:
			player.input_z = -1.0
		else:
			player.want_jump = true

func _on_up_up() -> void:
	held["up"] = false
	if player:
		player.input_z = 0.0

func _on_down_down() -> void:
	held["down"] = true
	if player:
		if held["guard"]:
			player.input_z = 1.0
		else:
			player.want_crouch = true

func _on_down_up() -> void:
	held["down"] = false
	if player:
		player.want_crouch = false
		player.input_z = 0.0

func _on_guard_down() -> void:
	held["guard"] = true
	if player:
		player.want_guard = true

func _on_guard_up() -> void:
	held["guard"] = false
	if player:
		player.want_guard = false
		player.input_z = 0.0

func _on_punch_pressed() -> void:
	if not player:
		return
	if held["guard"]:
		player.trigger_action("grapple_b")
	else:
		player.trigger_action("punch")

func _on_kick_pressed() -> void:
	if not player:
		return
	if held["guard"]:
		player.trigger_action("dodge")
	else:
		player.trigger_action("kick")

func _on_spec_pressed() -> void:
	if not player:
		return
	if player.energy >= 100.0:
		player.trigger_action("finisher")
	elif held["fwd"]:
		player.trigger_action("grapple_a")
	else:
		player.trigger_action("special")

func _process(_delta: float) -> void:
	if not player:
		return
	var dir_x := 0.0
	if held["fwd"]:
		dir_x += 1.0
	if held["back"]:
		dir_x -= 1.0
	player.input_x = dir_x
	if held["guard"]:
		if held["up"]:
			player.input_z = -1.0
		elif held["down"]:
			player.input_z = 1.0
		else:
			player.input_z = 0.0

func update_fighter_stats(fid: int, hp: float, en: float) -> void:
	if fid == 1:
		p1_hp_bar.value = hp
		p1_en_bar.value = en
	else:
		p2_hp_bar.value = hp
		p2_en_bar.value = en

func update_round_hud(round_num: int, time_left: float, p1_wins: int, p2_wins: int, banner: String) -> void:
	round_lbl.text = "الجولة %d" % round_num
	timer_lbl.text = "%d" % max(0, int(ceil(time_left)))
	banner_lbl.text = banner
	for i in 2:
		p1_dots[i].color = Color(0.95, 0.80, 0.15) if i < p1_wins else Color(0.3, 0.35, 0.42)
		p2_dots[i].color = Color(0.95, 0.80, 0.15) if i < p2_wins else Color(0.3, 0.35, 0.42)
