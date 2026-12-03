class_name GameHUD
extends Control

signal command_added(cmd: String)
signal command_removed(index: int)
signal loop_count_changed(index: int, new_count: int)
signal if_condition_toggled(index: int, next_cond: String)
signal program_cleared
signal run_requested
signal reset_requested
signal back_to_menu_requested
signal next_level_requested
signal retry_level_requested
signal speed_changed(multiplier: float)

@onready var mission_prompt_label: Label = %MissionPromptLabel
@onready var palette_grid: GridContainer = %PaletteGrid
@onready var program_list: VBoxContainer = %ProgramList
@onready var program_scroll: ScrollContainer = %ProgramScroll
@onready var run_button: Button = %RunButton
@onready var reset_button: Button = %ResetButton
@onready var clear_button: Button = %ClearButton
@onready var speed_button: Button = %SpeedButton
@onready var back_button: Button = %BackButton
@onready var level_title_label: Label = $WorldSide/LevelTitleLabel

# Modal de Vitória
@onready var victory_modal: Control = %VictoryModal
@onready var victory_title: Label = %VictoryTitle
@onready var victory_msg: Label = %VictoryMessage
@onready var next_level_btn: Button = %NextLevelButton

# Modal de Falha
@onready var failure_modal: Control = %FailureModal
@onready var failure_reason_label: Label = %FailureReasonLabel

const COMMAND_ITEM_SCENE = preload("res://scenes/ui/command_item.tscn")
const PALETTE_BUTTON_SCENE = preload("res://scenes/ui/palette_button.tscn")

var _command_items: Array[CommandItem] = []
var _allowed_commands: Array = []
var _loop_palette_btn: PaletteButton = null
var _is_running: bool = false
var _max_commands: int = 24
var _current_speed_index: int = 1
var _speeds = [0.5, 1.0, 2.0]
var _speed_labels = ["0.5X", "1X", "2X"]

func _ready() -> void:
	if speed_button:
		speed_button.text = _speed_labels[_current_speed_index]
	UISounds.register_buttons(self)

func setup_level(data: LevelData) -> void:
	level_title_label.text = data.title
	mission_prompt_label.text = data.mission_text
	_max_commands = data.max_commands
	
	setup_palette(data.allowed_commands)
	hide_modals()
	set_running_state(false)
	

func setup_palette(allowed_commands: Array) -> void:
	_allowed_commands = allowed_commands.duplicate()
	_loop_palette_btn = null
	for child in palette_grid.get_children():
		palette_grid.remove_child(child)
		child.queue_free()
		
	# Botões padrão na ordem da cena_principal.png
	var display_order = [
		CommandTypes.MOVE_FORWARD,
		CommandTypes.TURN_LEFT,
		CommandTypes.TURN_RIGHT,
		CommandTypes.COLLECT,
		CommandTypes.LOOP,
		CommandTypes.IF_COND,
		CommandTypes.ELSE,
		CommandTypes.FEED
	]
	
	for cmd in display_order:
		var btn = PALETTE_BUTTON_SCENE.instantiate() as PaletteButton
		palette_grid.add_child(btn)
		UISounds.register_buttons(btn)
		btn.setup(str(cmd))
		if cmd == CommandTypes.LOOP:
			_loop_palette_btn = btn
		
		# Desabilita se o comando não estiver liberado na fase
		if not allowed_commands.has(cmd):
			btn.disabled = true
			btn.modulate.a = 0.5
		
		btn.command_selected.connect(_on_palette_command_selected)

func update_program_display(commands: Array) -> void:
	_command_items.clear()
	for child in program_list.get_children():
		program_list.remove_child(child)
		child.queue_free()
	
	var open_loop_index: int = -1
	for i in range(commands.size()):
		var c = str(commands[i])
		if CommandTypes.is_loop_start(c):
			open_loop_index = i
		elif c == CommandTypes.LOOP_END:
			open_loop_index = -1
	
	var in_loop: bool = false
	var after_if: bool = false
	for i in range(commands.size()):
		var cmd_str = str(commands[i])
		var item = COMMAND_ITEM_SCENE.instantiate() as CommandItem
		program_list.add_child(item)
		
		if CommandTypes.is_loop_start(cmd_str):
			after_if = false
			var is_open = (i == open_loop_index)
			item.setup(i, cmd_str, 0, is_open, false)
			in_loop = true
		elif cmd_str == CommandTypes.LOOP_END:
			after_if = false
			in_loop = false
			item.setup(i, cmd_str, 0, false, false)
		elif CommandTypes.is_if_cmd(cmd_str) or cmd_str == CommandTypes.ELSE:
			var ind = 1 if in_loop else 0
			item.setup(i, cmd_str, ind, false, false)
			after_if = true
		else:
			var ind = (1 if in_loop else 0) + (1 if after_if else 0)
			item.setup(i, cmd_str, ind, false, after_if)
			after_if = false
		
		UISounds.register_buttons(item)
		item.delete_requested.connect(_on_item_delete_requested)
		item.loop_count_changed.connect(_on_item_loop_count_changed)
		item.if_condition_toggled.connect(_on_item_if_condition_toggled)
		item.close_loop_requested.connect(_on_close_loop_requested)
		_command_items.append(item)
	
	if _loop_palette_btn and _allowed_commands.has(CommandTypes.LOOP):
		if open_loop_index != -1:
			_loop_palette_btn.text = "✓ FIM REPETIR"
		else:
			_loop_palette_btn.text = CommandTypes.get_title(CommandTypes.LOOP)
		
	# Rolar automaticamente para o final
	await get_tree().process_frame
	if program_scroll:
		program_scroll.scroll_vertical = int(program_scroll.get_v_scroll_bar().max_value)

func highlight_command(index: int, active_loop_index: int = -1, current_iter: int = 0, total_iters: int = 0) -> void:
	for i in range(_command_items.size()):
		if is_instance_valid(_command_items[i]):
			_command_items[i].set_highlight(i == index or i == active_loop_index)
			if i == active_loop_index:
				_command_items[i].set_loop_progress(current_iter, total_iters)
			else:
				_command_items[i].set_loop_progress(0, 0)

func clear_highlights() -> void:
	for item in _command_items:
		if is_instance_valid(item):
			item.set_highlight(false)
			item.set_loop_progress(0, 0)

func set_running_state(running: bool) -> void:
	_is_running = running
	run_button.disabled = running
	clear_button.disabled = running
	
	for child in palette_grid.get_children():
		if child is PaletteButton:
			var allowed = _allowed_commands.has(child.command_type)
			child.disabled = running or (not allowed)
		elif child is Button:
			child.disabled = running
			
	for item in _command_items:
		if is_instance_valid(item):
			item.set_controls_disabled(running)

func show_victory(step_count: int, is_last_level: bool = false) -> void:
	victory_modal.visible = true
	victory_title.text = "🎉 Missão Concluída!"
	victory_msg.text = "O gatinho foi alimentado com sucesso em %d passos!\nParabéns, você pensou como um verdadeiro programador!" % step_count
	next_level_btn.visible = not is_last_level
	if is_last_level:
		next_level_btn.text = "Concluir"

func show_failure(reason: String) -> void:
	AudioManager.play_game_over_sfx()
	failure_modal.visible = true
	match reason:
		"bump_edge":
			failure_reason_label.text = "O robô atingiu a borda do gramado!\nRevise a sequência para mantê-lo dentro do caminho seguro."
		"bump_obstacle":
			failure_reason_label.text = "O robô esbarrou no arbusto!\nUse 'Vire à Esquerda' ou 'Vire à Direita' para desviar dos obstáculos."
		"nothing_to_collect":
			failure_reason_label.text = "O comando 'Coletar' foi executado, mas não há ração nessa casa!\nConduza o robô até a tigela primeiro."
		"not_at_animal":
			failure_reason_label.text = "O robô tentou alimentar, mas o animal não está nessa casa!\nLeve o robô até a gatinha Mia."
		"no_food_in_hands":
			failure_reason_label.text = "O robô chegou até a Mia, mas não está carregando a comida!\nLembre-se de usar 'Coletar' na ração antes de ir até ela."
		"food_not_collected":
			failure_reason_label.text = "A sequência terminou, mas a comida não foi recolhida!\nNão esqueça do bloco 'Coletar'."
		"empty_program":
			failure_reason_label.text = "Adicione comandos à lista antes de executar!"
		_:
			failure_reason_label.text = "A missão ainda não foi concluída. Ajuste os blocos e tente de novo!"

func hide_modals() -> void:
	victory_modal.visible = false
	failure_modal.visible = false

func _on_palette_command_selected(cmd: String) -> void:
	if not _is_running:
		command_added.emit(cmd)

func _on_item_delete_requested(index: int) -> void:
	if not _is_running:
		command_removed.emit(index)

func _on_item_loop_count_changed(index: int, new_count: int) -> void:
	if not _is_running:
		loop_count_changed.emit(index, new_count)

func _on_item_if_condition_toggled(index: int, next_cond: String) -> void:
	if not _is_running:
		if_condition_toggled.emit(index, next_cond)

func _on_close_loop_requested() -> void:
	if not _is_running:
		command_added.emit(CommandTypes.LOOP)

func _on_run_pressed() -> void:
	run_requested.emit()

func _on_reset_pressed() -> void:
	reset_requested.emit()

func _on_clear_pressed() -> void:
	program_cleared.emit()

func _on_speed_pressed() -> void:
	_current_speed_index = (_current_speed_index + 1) % _speeds.size()
	speed_button.text = _speed_labels[_current_speed_index]
	speed_changed.emit(_speeds[_current_speed_index])

func _on_back_pressed() -> void:
	back_to_menu_requested.emit()

func _on_next_level_pressed() -> void:
	hide_modals()
	next_level_requested.emit()

func _on_retry_pressed() -> void:
	hide_modals()
	retry_level_requested.emit()
