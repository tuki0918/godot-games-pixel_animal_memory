extends Control

const ICON_COLUMNS := 4
const ICON_ROWS := 2
const CARD_BACK_COLOR := Color("2f365f")
const CARD_FRONT_COLOR := Color("f7efd2")
const CARD_MATCHED_COLOR := Color("9bd67a")
const BOARD_COLOR := Color("171b2f")
const TEXT_COLOR := Color("f9f5dc")

const DIFFICULTIES := {
	"初心者": {"pairs": 4, "columns": 4},
	"中級者": {"pairs": 6, "columns": 4},
	"プロ": {"pairs": 8, "columns": 4},
}

var current_difficulty := "初心者"
var cards: Array[Dictionary] = []
var buttons: Array[Button] = []
var first_selection := -1
var second_selection := -1
var lock_board := false
var elapsed_time := 0.0
var moves := 0
var matches := 0
var game_running := false

var timer_label: Label
var moves_label: Label
var status_label: Label
var best_label: Label
var board_grid: GridContainer
var difficulty_buttons: Array[Button] = []
var restart_button: Button
var mismatch_timer: Timer
var icon_sheet: Texture2D
var recording_demo := false


func _ready() -> void:
	recording_demo = OS.get_cmdline_user_args().has("--recording-demo")
	icon_sheet = load("res://assets/animal_icons.png")
	_setup_ui()
	_start_game(current_difficulty)
	if recording_demo:
		call_deferred("_run_recording_demo")


func _process(delta: float) -> void:
	if game_running:
		elapsed_time += delta
		_update_labels()


func _setup_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 14)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("margin_left", 18)
	root.add_theme_constant_override("margin_top", 18)
	root.add_theme_constant_override("margin_right", 18)
	root.add_theme_constant_override("margin_bottom", 18)
	add_child(root)

	var background := ColorRect.new()
	background.color = Color("101322")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.z_index = -10
	add_child(background)
	move_child(background, 0)

	var title := Label.new()
	title.text = "PIXEL ANIMAL MEMORY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", TEXT_COLOR)
	root.add_child(title)

	var top_bar := HBoxContainer.new()
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_theme_constant_override("separation", 10)
	root.add_child(top_bar)

	for difficulty in DIFFICULTIES.keys():
		var button := Button.new()
		button.text = difficulty
		button.custom_minimum_size = Vector2(120, 42)
		button.pressed.connect(_on_difficulty_pressed.bind(difficulty))
		difficulty_buttons.append(button)
		top_bar.add_child(button)

	restart_button = Button.new()
	restart_button.text = "リスタート"
	restart_button.custom_minimum_size = Vector2(130, 42)
	restart_button.pressed.connect(func() -> void: _start_game(current_difficulty))
	top_bar.add_child(restart_button)

	var info_bar := HBoxContainer.new()
	info_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	info_bar.add_theme_constant_override("separation", 22)
	root.add_child(info_bar)

	timer_label = _make_info_label()
	moves_label = _make_info_label()
	best_label = _make_info_label()
	info_bar.add_child(timer_label)
	info_bar.add_child(moves_label)
	info_bar.add_child(best_label)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color("ffd166"))
	root.add_child(status_label)

	var board_panel := PanelContainer.new()
	board_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var board_style := StyleBoxFlat.new()
	board_style.bg_color = BOARD_COLOR
	board_style.border_color = Color("495075")
	board_style.set_border_width_all(4)
	board_style.corner_radius_top_left = 6
	board_style.corner_radius_top_right = 6
	board_style.corner_radius_bottom_left = 6
	board_style.corner_radius_bottom_right = 6
	board_style.content_margin_left = 18
	board_style.content_margin_right = 18
	board_style.content_margin_top = 18
	board_style.content_margin_bottom = 18
	board_panel.add_theme_stylebox_override("panel", board_style)
	root.add_child(board_panel)

	board_grid = GridContainer.new()
	board_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board_grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	board_grid.add_theme_constant_override("h_separation", 12)
	board_grid.add_theme_constant_override("v_separation", 12)
	board_panel.add_child(board_grid)

	mismatch_timer = Timer.new()
	mismatch_timer.one_shot = true
	mismatch_timer.wait_time = 0.65
	mismatch_timer.timeout.connect(_hide_mismatched_cards)
	add_child(mismatch_timer)


func _make_info_label() -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", TEXT_COLOR)
	return label


func _on_difficulty_pressed(difficulty: String) -> void:
	_start_game(difficulty)


func _start_game(difficulty: String) -> void:
	current_difficulty = difficulty
	var settings: Dictionary = DIFFICULTIES[current_difficulty]
	var pair_count: int = settings["pairs"]
	board_grid.columns = settings["columns"]
	_clear_board()
	_build_cards(pair_count)
	first_selection = -1
	second_selection = -1
	lock_board = false
	elapsed_time = 0.0
	moves = 0
	matches = 0
	game_running = true
	status_label.text = "同じ動物を探して、最速クリアを狙おう"
	_update_labels()
	_update_difficulty_buttons()


func _clear_board() -> void:
	for child in board_grid.get_children():
		child.queue_free()
	buttons.clear()
	cards.clear()


func _build_cards(pair_count: int) -> void:
	var ids: Array[int] = []
	for id in range(pair_count):
		ids.append(id)
		ids.append(id)
	ids.shuffle()

	for index in range(ids.size()):
		var animal_id := ids[index]
		cards.append({"id": animal_id, "revealed": false, "matched": false})
		var button := Button.new()
		button.custom_minimum_size = _card_size(pair_count)
		button.focus_mode = Control.FOCUS_NONE
		button.clip_contents = true
		button.pressed.connect(_on_card_pressed.bind(index))
		button.add_theme_stylebox_override("normal", _card_style(CARD_BACK_COLOR))
		button.add_theme_stylebox_override("hover", _card_style(Color("3f4a84")))
		button.add_theme_stylebox_override("pressed", _card_style(Color("232946")))
		buttons.append(button)
		board_grid.add_child(button)
		_render_card(index)


func _card_size(pair_count: int) -> Vector2:
	if pair_count <= 4:
		return Vector2(132, 152)
	if pair_count <= 6:
		return Vector2(116, 132)
	return Vector2(104, 120)


func _card_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("f7d56b")
	style.set_border_width_all(4)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	return style


func _on_card_pressed(index: int) -> void:
	if lock_board or cards[index]["matched"] or cards[index]["revealed"]:
		return

	cards[index]["revealed"] = true
	_render_card(index)

	if first_selection == -1:
		first_selection = index
		return

	second_selection = index
	moves += 1
	_update_labels()

	if cards[first_selection]["id"] == cards[second_selection]["id"]:
		_mark_match()
	else:
		lock_board = true
		mismatch_timer.start()


func _mark_match() -> void:
	cards[first_selection]["matched"] = true
	cards[second_selection]["matched"] = true
	_render_card(first_selection)
	_render_card(second_selection)
	first_selection = -1
	second_selection = -1
	matches += 1
	if matches >= int(DIFFICULTIES[current_difficulty]["pairs"]):
		_finish_game()


func _hide_mismatched_cards() -> void:
	if first_selection >= 0:
		cards[first_selection]["revealed"] = false
		_render_card(first_selection)
	if second_selection >= 0:
		cards[second_selection]["revealed"] = false
		_render_card(second_selection)
	first_selection = -1
	second_selection = -1
	lock_board = false


func _finish_game() -> void:
	game_running = false
	var best_key := _best_key()
	var best_time := _get_best_time(best_key)
	if best_time <= 0.0 or elapsed_time < best_time:
		_set_best_time(best_key, elapsed_time)
		status_label.text = "新記録! %s でクリア" % _format_time(elapsed_time)
	else:
		status_label.text = "クリア! %s" % _format_time(elapsed_time)
	_update_labels()
	if recording_demo:
		get_tree().create_timer(1.0).timeout.connect(func() -> void: get_tree().quit())


func _run_recording_demo() -> void:
	await get_tree().create_timer(0.7).timeout
	_start_game("初心者")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout

	for pair_id in range(int(DIFFICULTIES[current_difficulty]["pairs"])):
		var pair_indexes := _find_pair_indexes(pair_id)
		if pair_indexes.size() != 2:
			return
		_on_card_pressed(pair_indexes[0])
		await get_tree().create_timer(0.35).timeout
		_on_card_pressed(pair_indexes[1])
		await get_tree().create_timer(0.55).timeout


func _find_pair_indexes(pair_id: int) -> Array[int]:
	var indexes: Array[int] = []
	for index in range(cards.size()):
		if int(cards[index]["id"]) == pair_id:
			indexes.append(index)
	return indexes


func _render_card(index: int) -> void:
	var button := buttons[index]
	for child in button.get_children():
		child.queue_free()

	var card: Dictionary = cards[index]
	if card["matched"]:
		button.add_theme_stylebox_override("normal", _card_style(CARD_MATCHED_COLOR))
	elif card["revealed"]:
		button.add_theme_stylebox_override("normal", _card_style(CARD_FRONT_COLOR))
	else:
		button.add_theme_stylebox_override("normal", _card_style(CARD_BACK_COLOR))

	if card["revealed"] or card["matched"]:
		var icon := TextureRect.new()
		icon.texture = _animal_texture(card["id"])
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 12
		icon.offset_top = 12
		icon.offset_right = -12
		icon.offset_bottom = -12
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
	else:
		var back := Label.new()
		back.text = "?"
		back.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		back.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		back.add_theme_font_size_override("font_size", 46)
		back.add_theme_color_override("font_color", Color("f7d56b"))
		back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(back)


func _animal_texture(id: int) -> AtlasTexture:
	var source_size := icon_sheet.get_size()
	var cell_size := Vector2(source_size.x / ICON_COLUMNS, source_size.y / ICON_ROWS)
	var column := id % ICON_COLUMNS
	var row := id / ICON_COLUMNS
	var texture := AtlasTexture.new()
	texture.atlas = icon_sheet
	texture.region = Rect2(Vector2(column, row) * cell_size, cell_size)
	return texture


func _update_labels() -> void:
	timer_label.text = "TIME %s" % _format_time(elapsed_time)
	moves_label.text = "MOVES %d" % moves
	var best_time := _get_best_time(_best_key())
	best_label.text = "BEST %s" % ("--:--" if best_time <= 0.0 else _format_time(best_time))


func _update_difficulty_buttons() -> void:
	for button in difficulty_buttons:
		button.disabled = button.text == current_difficulty


func _format_time(seconds: float) -> String:
	var total := int(seconds)
	var minutes := total / 60
	var remaining := total % 60
	var hundredths := int((seconds - total) * 100.0)
	return "%02d:%02d.%02d" % [minutes, remaining, hundredths]


func _best_key() -> String:
	return "best_time_%s" % current_difficulty


func _get_best_time(key: String) -> float:
	if not FileAccess.file_exists("user://scores.cfg"):
		return 0.0
	var config := ConfigFile.new()
	if config.load("user://scores.cfg") != OK:
		return 0.0
	return float(config.get_value("scores", key, 0.0))


func _set_best_time(key: String, value: float) -> void:
	var config := ConfigFile.new()
	if FileAccess.file_exists("user://scores.cfg"):
		config.load("user://scores.cfg")
	config.set_value("scores", key, value)
	config.save("user://scores.cfg")
