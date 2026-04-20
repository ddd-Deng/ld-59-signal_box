class_name GameState
extends Node2D

const CommandMergeServiceScript = preload("res://scripts/core/command_merge_service.gd")
const BoardOccupancyServiceScript = preload("res://scripts/core/board_occupancy_service.gd")
const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")
const DelayRuleServiceScript = preload("res://scripts/core/delay_rule_service.gd")
const EnemyInteractionServiceScript = preload("res://scripts/core/enemy_interaction_service.gd")
const InputMappingServiceScript = preload("res://scripts/core/input_mapping_service.gd")
const BoardTacticsServiceScript = preload("res://scripts/core/board_tactics_service.gd")
const PlayerIndicatorServiceScript = preload("res://scripts/core/player_indicator_service.gd")
const BoardRenderServiceScript = preload("res://scripts/core/board_render_service.gd")
const PushAnimationServiceScript = preload("res://scripts/core/push_animation_service.gd")
const PushFlowServiceScript = preload("res://scripts/core/push_flow_service.gd")
const QueueViewModelServiceScript = preload("res://scripts/core/queue_view_model_service.gd")
const TurnResolutionServiceScript = preload("res://scripts/core/turn_resolution_service.gd")
const UiTextServiceScript = preload("res://scripts/core/ui_text_service.gd")
const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")
const ActionFxServiceScript = preload("res://scripts/core/action_fx_service.gd")
const ActionExecutionServiceScript = preload("res://scripts/core/action_execution_service.gd")
const LevelRepositoryScript = preload("res://scripts/levels/level_repository.gd")
const EnemyMeleeScene: PackedScene = preload("res://scenes/entities/enemy_melee.tscn")
const EnemyPusherScene: PackedScene = preload("res://scenes/entities/enemy_pusher.tscn")
const LEVEL_BACKGROUND_TEXTURE: Texture2D = preload("res://Sprite-0001.png")
const SFX_SIGNAL_STREAM: AudioStream = preload("res://sound_effect/signal.wav")
const SFX_HIT_STREAM: AudioStream = preload("res://sound_effect/hit.wav")
const SFX_BASH_STREAM: AudioStream = preload("res://sound_effect/jitui.wav")
const SFX_PUSH_STREAM: AudioStream = preload("res://sound_effect/pushBox.wav")
const SFX_PUSH_PP_STREAM: AudioStream = preload("res://sound_effect/pushBox2.wav")
const WIN_SFX_STREAMS: Array[AudioStream] = [
	preload("res://sound_effect/win2.wav"),
	preload("res://sound_effect/win3.wav")
]

const SIDE_MARGIN := 16.0
const LAYOUT_GAP := 12.0
const INFO_PANEL_HEIGHT := 148.0
const SIDEBAR_MIN_WIDTH := 280.0
const SIDEBAR_MAX_WIDTH := 360.0
const COMMAND_PANEL_HEIGHT := 204.0
const MIN_TILE_SIZE := 12.0
const MAX_TILE_SIZE := 180.0
const PUSH_ANIM_PRE_DELAY := 0.08
const PUSH_ANIM_MOVE_DURATION := 0.14
const RESOLVE_PREVIEW_GAP := 0.18
const RESOLVE_ENTRY_GAP := 0.16
const STACK_ACTION_GAP := 0.14
const COMBO_ATTACK_BASH_STEP_GAP := 0.12
const COMBO_ATTACK_PUSH_STEP_GAP := 0.12
const TARGET_LOCK_PREVIEW_GAP := 0.12
const ENEMY_PHASE_PRE_GAP := 0.14
const ENEMY_MOVE_DURATION := 0.20
const ENEMY_MOVE_STEP_GAP := 0.10
const ENEMY_ATTACK_PREVIEW_GAP := 0.26
const ENEMY_ATTACK_STEP_GAP := 0.16
const ENEMY_ATTACK_HIT_GAP := 0.12
const ENEMY_ATTACK_STAGGER_TURNS := 1
const ENEMY_PHASE_POST_GAP := 0.12
const FX_ATTACK_DURATION := 0.18
const FX_BASH_DURATION := 0.20
const FX_RING_DURATION := 0.24
const FX_PUSH_TRAIL_DURATION := 0.26
const FX_HIT_DURATION := 0.16
const GUIDE_POPUP_BUFFER_SECONDS := 0.48
const PLAYER_MAX_HP := 10
const ENEMY_MAX_HP := 5
const DMG_ATTACK_A := 1
const DMG_ATTACK_RING := 2
const DMG_ATTACK_PUSH := 2
const DMG_ATTACK_BASH := 2
const DMG_SQUEEZE := 1

enum Phase {
	MOVE,
	COMMAND,
	RESOLVE,
	LEVEL_END,
}

@onready var _hud: HudLayer = $HUD
@onready var _queue_panel: QueuePanelLayer = $QueuePanel
@onready var _info_panel: PanelContainer = $HUD/InfoPanel
@onready var _command_panel: PanelContainer = $HUD/CommandPanel
@onready var _mode_panel: PanelContainer = $HUD/ModePanel
@onready var _combo_guide_panel: PanelContainer = $HUD/ComboGuidePanel
@onready var _attack_button: Button = $HUD/CommandPanel/VBoxContainer/ButtonsRow/AttackButton
@onready var _bash_button: Button = $HUD/CommandPanel/VBoxContainer/ButtonsRow/BashButton
@onready var _push_button: Button = $HUD/CommandPanel/VBoxContainer/ButtonsRow/PushButton
@onready var _queue_container: PanelContainer = $QueuePanel/QueueContainer
@onready var _enemy_layer: Node2D = $EnemyLayer
@onready var _bgm_player: AudioStreamPlayer = $BgmPlayer

var _sfx_signal_player: AudioStreamPlayer
var _sfx_hit_player: AudioStreamPlayer
var _sfx_bash_player: AudioStreamPlayer
var _sfx_push_player: AudioStreamPlayer
var _sfx_push_pp_player: AudioStreamPlayer
var _sfx_win_player: AudioStreamPlayer

var _levels: Array[Dictionary] = []
var _level_index: int = 0
var _level: Dictionary = {}

var _queue: SignalQueue = SignalQueue.new()
var _board_occupancy_service = BoardOccupancyServiceScript.new()
var _board_render_service = BoardRenderServiceScript.new()
var _board_tactics_service = BoardTacticsServiceScript.new()
var _enemy_interaction_service = EnemyInteractionServiceScript.new()
var _player_indicator_service = PlayerIndicatorServiceScript.new()
var _push_animation_service = PushAnimationServiceScript.new()
var _push_flow_service = PushFlowServiceScript.new()
var _queue_view_model_service = QueueViewModelServiceScript.new()
var _turn_resolution_service = TurnResolutionServiceScript.new()
var _action_fx_service = ActionFxServiceScript.new()
var _action_execution_service = ActionExecutionServiceScript.new()

var _phase: int = Phase.MOVE
var _turn: int = 1
var _turns_left: int = 0
var _has_turn_limit: bool = false
var _quick_channel_mode_fast: bool = false
var _signal_send_count_by_type: Dictionary = {
	"attack_a": 0,
	"bash_b": 0,
	"push": 0,
}

var _level_completed: bool = false
var _level_failed: bool = false
var _status_message: String = ""
var _player_hp: int = PLAYER_MAX_HP

var _player_pos: Vector2i = Vector2i.ZERO
var _facing_dir: Vector2i = Vector2i.RIGHT
var _boxes: Array[Vector2i] = []
var _goals: Array[Vector2i] = []
var _walls: Array[Vector2i] = []
var _enemies: Array[Vector2i] = []
var _initial_enemy_count: int = 0
var _enemy_hps: Array[int] = []
var _enemy_states: Array[Dictionary] = []
var _enemy_nodes: Array[Node2D] = []
var _next_enemy_id: int = 1
var _enemy_move_sync_paused: bool = false
var _enemy_attack_preview_entries: Array[Dictionary] = []
var _pulse_tiles: Array[Vector2i] = []
var _grid_offset: Vector2 = Vector2.ZERO
var _last_viewport_size: Vector2 = Vector2.ZERO
var _tile_size: float = 64.0
var _push_anim: Dictionary = {
	"active": false,
	"elapsed": 0.0,
	"box_index": -1,
	"from_cell": Vector2i.ZERO,
	"to_cell": Vector2i.ZERO,
}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _action_fx: Array[Dictionary] = []
var _resolve_range_entries: Array[Dictionary] = []
var _resolve_range_visible: bool = false
var _selected_target_visible: bool = false
var _selected_target_cell: Vector2i = Vector2i.ZERO
var _selected_target_kind: String = "attack"
var _show_debug_queue_details: bool = false
var _tutorial_hints_seen: Dictionary = {}
var _tutorial_hint_text: String = ""
var _in_main_menu: bool = true
var _can_resume_from_menu: bool = false
var _objective_overlay_active: bool = false
var _objective_overlay_context: String = ""
var _scheduled_objective_context: String = ""
var _scheduled_objective_text: String = ""
var _scheduled_objective_show_at_ms: int = -1

var _level1_moved_once: bool = false
var _level1_push_prompt_triggered: bool = false
var _level1_waiting_push_click: bool = false
var _level1_push_signal_sent: bool = false
var _level1_delay_prompt_triggered: bool = false
var _shown_objective_tips: Array[Dictionary] = []
var _replay_objective_queue: Array[Dictionary] = []
var _is_replaying_objective_tips: bool = false
var _win_sfx_played_this_level: bool = false


func _ready() -> void:
	_rng.randomize()
	_setup_bgm_loop()
	_setup_sfx_players()
	_attack_button.pressed.connect(_on_attack_button_pressed)
	_bash_button.pressed.connect(_on_bash_button_pressed)
	_push_button.pressed.connect(_on_push_button_pressed)
	_hud.menu_level_selected.connect(_on_menu_level_selected)
	_hud.level_complete_next_requested.connect(_on_level_complete_next_requested)
	_hud.level_complete_menu_requested.connect(_on_level_complete_menu_requested)
	_hud.level_objective_confirmed.connect(_on_level_objective_confirmed)
	_hud.hint_history_requested.connect(_on_hint_history_requested)
	_levels = LevelRepositoryScript.build_levels()
	_hud.setup_main_menu(_levels)
	_open_main_menu()


func _setup_bgm_loop() -> void:
	if _bgm_player == null or _bgm_player.stream == null:
		return

	_bgm_player.volume_db = -9.0

	if _bgm_player.stream is AudioStreamMP3:
		var mp3_stream: AudioStreamMP3 = _bgm_player.stream as AudioStreamMP3
		mp3_stream.loop = true
	elif _bgm_player.stream is AudioStreamOggVorbis:
		var ogg_stream: AudioStreamOggVorbis = _bgm_player.stream as AudioStreamOggVorbis
		ogg_stream.loop = true

	if not _bgm_player.playing:
		_bgm_player.play()


func _setup_sfx_players() -> void:
	_sfx_signal_player = _create_sfx_player("SfxSignal", SFX_SIGNAL_STREAM)
	_sfx_hit_player = _create_sfx_player("SfxHit", SFX_HIT_STREAM)
	_sfx_bash_player = _create_sfx_player("SfxBash", SFX_BASH_STREAM)
	_sfx_push_player = _create_sfx_player("SfxPush", SFX_PUSH_STREAM)
	_sfx_push_pp_player = _create_sfx_player("SfxPushPP", SFX_PUSH_PP_STREAM)
	_sfx_win_player = _create_sfx_player("SfxWin", WIN_SFX_STREAMS[0])


func _create_sfx_player(player_name: String, stream: AudioStream, volume_db: float = 0.0) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.name = player_name
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	return player


func _play_sfx(player: AudioStreamPlayer) -> void:
	if player == null or player.stream == null:
		return
	player.stop()
	player.play()


func _play_signal_sfx() -> void:
	_play_sfx(_sfx_signal_player)


func _play_hit_sfx() -> void:
	_play_sfx(_sfx_hit_player)


func _play_bash_sfx() -> void:
	_play_sfx(_sfx_bash_player)


func _play_push_sfx() -> void:
	_play_sfx(_sfx_push_player)


func _play_push_pp_sfx() -> void:
	_play_sfx(_sfx_push_pp_player)


func _play_win_sfx() -> void:
	if _sfx_win_player == null or WIN_SFX_STREAMS.is_empty():
		return
	var pick_index: int = _rng.randi_range(0, WIN_SFX_STREAMS.size() - 1)
	_sfx_win_player.stream = WIN_SFX_STREAMS[pick_index]
	_play_sfx(_sfx_win_player)


func _process(delta: float) -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size != _last_viewport_size:
		_update_layout()
		queue_redraw()

	_try_show_scheduled_objective_overlay()

	if _in_main_menu:
		return

	if bool(_push_anim.get("active", false)):
		_update_push_animation(delta)

	if not _action_fx.is_empty():
		_update_action_fx(delta)

	if not _enemy_move_sync_paused:
		_sync_enemy_nodes_from_runtime_state()


func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventKey:
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	if _objective_overlay_active:
		if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER or key_event.keycode == KEY_SPACE:
			_hud.confirm_level_objective_overlay()
		return

	if key_event.keycode == KEY_ESCAPE:
		if _in_main_menu:
			if _can_resume_from_menu:
				_close_main_menu_and_resume()
			return

		if _phase == Phase.RESOLVE:
			_status_message = _loc("请等待当前结算完成后再返回主菜单。", "Please wait for resolve to finish before returning to menu.")
			_update_ui()
			queue_redraw()
			return

		_open_main_menu(true)
		return

	if _in_main_menu:
		return

	if key_event.keycode == KEY_R:
		_setup_level(_level_index)
		return

	if key_event.keycode == KEY_F3:
		_show_debug_queue_details = not _show_debug_queue_details
		if _queue_panel != null:
			_queue_panel.set_details_visible(_show_debug_queue_details)
		_update_ui()
		queue_redraw()
		return

	if key_event.keycode == KEY_Q and _phase != Phase.LEVEL_END:
		_toggle_quick_channel_mode()
		return

	if _phase == Phase.LEVEL_END:
		return

	if _phase == Phase.MOVE:
		_handle_move_input(key_event.keycode)
		return

	if _phase == Phase.COMMAND:
		_handle_command_input(key_event.keycode)
		return


func _draw() -> void:
	_draw_level_background()

	if _in_main_menu or _level.is_empty():
		return

	var center: Vector2 = _board_render_service.draw_board(
		self,
		_level,
		_tile_size,
		_grid_offset,
		_walls,
		_goals,
		_pulse_tiles,
		_is_pulse_active(_turn),
		_enemies,
		_enemy_hps,
		_boxes,
		_push_anim,
		_push_anim_progress(),
		_player_pos,
		false
	)

	var queue_snapshot: Array[Dictionary] = _queue.snapshot()

	# 判定区范围提示：仅在下令阶段展示“下回合将触发”的攻击范围。
	if _phase == Phase.COMMAND:
		_player_indicator_service.draw_next_turn_attack_ranges(
			self,
			true,
			_turn,
			queue_snapshot,
			_player_pos,
			_level,
			_tile_size,
			_grid_offset
		)
	elif _phase == Phase.RESOLVE and _resolve_range_visible:
		_player_indicator_service.draw_attack_ranges_for_entries(
			self,
			_resolve_range_entries,
			_player_pos,
			_level,
			_tile_size,
			_grid_offset
		)

	if _selected_target_visible:
		_player_indicator_service.draw_selected_target_cell(
			self,
			_selected_target_cell,
			_selected_target_kind,
			_level,
			_tile_size,
			_grid_offset
		)

	# 敌人攻击预警：显示即将攻击的目标格与伤害值。
	if not _enemy_attack_preview_entries.is_empty():
		_draw_enemy_attack_preview()

	# 敌人攻击意图提示：头顶图标 + 十字攻击范围。
	_draw_enemy_attack_intent_overlay()

	# 玩家身上的彩色提示点：表达“下回合触发区将执行 A/B/P”。
	var trigger_flags: Dictionary = _player_indicator_service.get_next_turn_trigger_command_flags(
		_phase == Phase.COMMAND,
		_turn,
		queue_snapshot
	)
	_player_indicator_service.draw_player_trigger_indicator(self, center, trigger_flags, _tile_size)

	# 行动特效层：攻击/击退/组合技反馈。
	_draw_action_fx()


func _draw_level_background() -> void:
	if LEVEL_BACKGROUND_TEXTURE == null:
		return

	var viewport_rect: Rect2 = get_viewport_rect()
	var viewport_size: Vector2 = viewport_rect.size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	var tex_size: Vector2 = LEVEL_BACKGROUND_TEXTURE.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return

	# 保持比例并铺满屏幕，超出部分居中裁切。
	var scale_factor: float = maxf(viewport_size.x / tex_size.x, viewport_size.y / tex_size.y)
	var draw_size: Vector2 = tex_size * scale_factor
	var draw_pos: Vector2 = (viewport_size - draw_size) * 0.5
	draw_texture_rect(LEVEL_BACKGROUND_TEXTURE, Rect2(draw_pos, draw_size), false)


func _setup_level(index: int) -> void:
	_level_index = clamp(index, 0, _levels.size() - 1)
	_level = _levels[_level_index].duplicate(true)

	_player_pos = Vector2i(_level["player_start"])
	_facing_dir = Vector2i.RIGHT
	_boxes = _copy_cells(_level["boxes"])
	_goals = _copy_cells(_level["goals"])
	_walls = _copy_cells(_level["walls"])
	_load_enemy_runtime_from_level()
	_initial_enemy_count = _enemies.size()
	_pulse_tiles = _copy_cells(_level["pulse_tiles"])
	_player_hp = PLAYER_MAX_HP

	_turn = 1
	var max_turns: int = int(_level.get("max_turns", 0))
	_has_turn_limit = max_turns > 0
	_turns_left = max_turns if _has_turn_limit else -1
	_quick_channel_mode_fast = false
	_reset_signal_send_limits()

	_queue.clear()
	_phase = Phase.MOVE
	_level_completed = false
	_level_failed = false
	_push_anim = _push_animation_service.make_idle_state()
	_resolve_range_entries.clear()
	_resolve_range_visible = false
	_selected_target_visible = false
	_enemy_attack_preview_entries.clear()
	_action_fx.clear()
	_status_message = _loc("先移动一格开始回合。", "Move one tile first to start the turn.")
	_tutorial_hints_seen.clear()
	_tutorial_hint_text = ""
	_in_main_menu = false
	_can_resume_from_menu = false
	_hud.show_main_menu(false)
	_hud.hide_level_complete_overlay()
	_hud.hide_level_objective_overlay()
	_queue_panel.visible = true
	_enemy_layer.visible = true
	_objective_overlay_active = false
	_objective_overlay_context = ""
	_win_sfx_played_this_level = false
	_reset_level_tutorial_runtime_state()

	var level_start_objective: String = _level_start_objective_message(_level_index)
	if level_start_objective != "":
		_show_objective_overlay("level_start", level_start_objective)

	_update_layout()
	_sync_enemy_nodes_from_runtime_state()
	_update_ui()
	queue_redraw()


func _update_layout() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	_last_viewport_size = viewport_size

	# 顶部采用“信息区 + 指令区”同一行，底部为全宽队列行，中间留给棋盘。
	var command_width: float = clampf(viewport_size.x * 0.20, SIDEBAR_MIN_WIDTH, SIDEBAR_MAX_WIDTH)
	var info_right: float = maxf(
		SIDE_MARGIN + 240.0,
		viewport_size.x - SIDE_MARGIN - command_width - LAYOUT_GAP
	)

	_info_panel.offset_left = SIDE_MARGIN
	_info_panel.offset_top = SIDE_MARGIN
	_info_panel.offset_right = info_right
	_info_panel.offset_bottom = SIDE_MARGIN + INFO_PANEL_HEIGHT

	_command_panel.offset_left = info_right + LAYOUT_GAP
	_command_panel.offset_top = SIDE_MARGIN
	_command_panel.offset_right = viewport_size.x - SIDE_MARGIN
	_command_panel.offset_bottom = SIDE_MARGIN + COMMAND_PANEL_HEIGHT

	# 使用控件实际渲染高度计算棋盘安全区，避免文本溢出时压住棋盘。
	var info_bottom: float = _info_panel.offset_top + _info_panel.size.y
	var command_bottom: float = _command_panel.offset_top + _command_panel.size.y

	var queue_height: float = clampf(viewport_size.y * 0.24, 180.0, 300.0)
	_queue_container.offset_left = SIDE_MARGIN
	_queue_container.offset_top = viewport_size.y - queue_height - maxf(8.0, SIDE_MARGIN * 0.5)
	_queue_container.offset_right = viewport_size.x - SIDE_MARGIN
	_queue_container.offset_bottom = viewport_size.y - SIDE_MARGIN

	var mode_width: float = clampf(viewport_size.x * 0.26, 300.0, 430.0)
	var mode_top: float = info_bottom + LAYOUT_GAP
	var mode_bottom_limit: float = _queue_container.offset_top - LAYOUT_GAP
	var mode_height: float = clampf(viewport_size.y * 0.32, 230.0, 360.0)
	_mode_panel.offset_left = SIDE_MARGIN
	_mode_panel.offset_top = mode_top
	_mode_panel.offset_right = SIDE_MARGIN + mode_width
	_mode_panel.offset_bottom = minf(mode_bottom_limit, mode_top + mode_height)
	_mode_panel.visible = _should_show_mode_panel()

	var combo_visible: bool = _should_show_combo_guide_panel()
	_combo_guide_panel.visible = combo_visible
	if combo_visible:
		var combo_top: float = info_bottom + LAYOUT_GAP
		if _mode_panel.visible:
			combo_top = _mode_panel.offset_bottom + LAYOUT_GAP
		var combo_height: float = clampf(viewport_size.y * 0.34, 220.0, 360.0)
		_combo_guide_panel.offset_left = SIDE_MARGIN
		_combo_guide_panel.offset_top = combo_top
		_combo_guide_panel.offset_right = SIDE_MARGIN + mode_width
		_combo_guide_panel.offset_bottom = minf(mode_bottom_limit, combo_top + combo_height)

	var playable_bounds: Vector2i = BoardQueryServiceScript.get_playable_bounds_size(_level)
	var board_cells_w: int = maxi(1, playable_bounds.x)
	var board_cells_h: int = maxi(1, playable_bounds.y)

	var board_area_left: float = SIDE_MARGIN
	var left_panels_right: float = SIDE_MARGIN
	if _mode_panel.visible:
		left_panels_right = maxf(left_panels_right, _mode_panel.offset_right)
	if _combo_guide_panel.visible:
		left_panels_right = maxf(left_panels_right, _combo_guide_panel.offset_right)
	if left_panels_right > SIDE_MARGIN:
		board_area_left = maxf(SIDE_MARGIN, left_panels_right + LAYOUT_GAP)
	var board_area_top: float = maxf(info_bottom, command_bottom) + LAYOUT_GAP
	var board_area_right: float = viewport_size.x - SIDE_MARGIN
	var board_area_bottom: float = _queue_container.offset_top - LAYOUT_GAP

	var available: Vector2 = Vector2(
		maxf(0.0, board_area_right - board_area_left),
		maxf(0.0, board_area_bottom - board_area_top)
	)

	var tile_by_width: float = floor(available.x / float(maxi(1, board_cells_w)))
	var tile_by_height: float = floor(available.y / float(maxi(1, board_cells_h)))
	_tile_size = clampf(minf(tile_by_width, tile_by_height), MIN_TILE_SIZE, MAX_TILE_SIZE)

	var board_width: float = float(board_cells_w) * _tile_size
	var board_height: float = float(board_cells_h) * _tile_size

	_grid_offset = Vector2(
		board_area_left + maxf(0.0, (available.x - board_width) * 0.5),
		board_area_top + maxf(0.0, (available.y - board_height) * 0.5)
	)


func _handle_move_input(keycode: int) -> void:
	var dir: Vector2i = _keycode_to_dir(keycode)
	if dir == Vector2i.ZERO:
		return

	if _phase == Phase.COMMAND:
		if not _try_move(dir):
			_update_ui()
			queue_redraw()
			return
		_turn += 1
		_start_resolve_after_player_move()
		return

	if _try_move(dir):
		_start_resolve_after_player_move()
	else:
		_update_ui()
		queue_redraw()


# 先把玩家移动结果展示出来，再进入回合结算，避免观感上“敌人先动玩家后动”。
func _start_resolve_after_player_move() -> void:
	_phase = Phase.RESOLVE
	_update_ui()
	queue_redraw()
	await get_tree().process_frame
	await _resolve_turn()


func _handle_command_input(keycode: int) -> void:
	if _keycode_to_dir(keycode) != Vector2i.ZERO:
		_handle_move_input(keycode)
		return

	if keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		_status_message = _loc("本回合可继续下令；输入方向键进入下一回合。", "You can keep issuing commands this turn; press a move direction to advance.")
		_update_ui()
		queue_redraw()
		return

	if keycode == KEY_BACKSPACE:
		_enqueue_action("delete_oldest", {})
		_update_ui()
		queue_redraw()
		return

	if keycode == KEY_X:
		_try_issue_attack_command()
		return

	if keycode == KEY_C:
		_try_issue_bash_command()
		return

	if keycode == KEY_Z:
		_undo_last_sent_signal_this_turn()
		return


func _on_attack_button_pressed() -> void:
	if _phase != Phase.COMMAND:
		return
	_try_issue_attack_command()


func _on_bash_button_pressed() -> void:
	if _phase != Phase.COMMAND:
		return
	_try_issue_bash_command()


func _on_push_button_pressed() -> void:
	if _phase != Phase.COMMAND:
		return
	_try_issue_push_command()


func _try_issue_attack_command() -> void:
	_try_issue_signal_command("attack_a", _signal_action_name("attack_a"))


func _try_issue_bash_command() -> void:
	_try_issue_signal_command("bash_b", _signal_action_name("bash_b"))


func _try_issue_push_command() -> void:
	_try_issue_signal_command("push", _signal_action_name("push"))


func _undo_last_sent_signal_this_turn() -> void:
	var removed: Dictionary = _queue.delete_latest_issued_signal(_turn)
	if removed.is_empty():
		_status_message = _loc("本回合没有可撤销的已发送信号。", "No sent signal can be undone this turn.")
		_update_ui()
		queue_redraw()
		return

	var action_type: String = String(removed.get("type", ""))
	var action_name: String = _signal_action_name(action_type)
	var current_count: int = _signal_sent_count(action_type)
	if current_count > 0:
		_signal_send_count_by_type[action_type] = current_count - 1

	_status_message = _loc("已撤销本回合发送的%s，发送次数已返还。", "Undid %s sent this turn, and refunded its send count.", [action_name])
	_update_ui()
	queue_redraw()


func _try_issue_signal_command(action_type: String, action_name: String) -> void:
	if not _is_signal_command_enabled_this_level(action_type):
		_status_message = _signal_disabled_message(action_type)
		_update_ui()
		queue_redraw()
		return

	var limit: int = _signal_send_limit_per_turn()
	var used_count: int = _signal_sent_count(action_type)
	if used_count >= limit:
		_status_message = _loc(
			"本回合%s次数已用完（%d/%d），下回合恢复。",
			"%s is exhausted this turn (%d/%d), and will recover next turn.",
			[action_name, used_count, limit]
		)
		_update_ui()
		queue_redraw()
		return

	_enqueue_action(action_type, {})
	_play_signal_sfx()
	_signal_send_count_by_type[action_type] = used_count + 1
	if _level_index == 0 and action_type == "push":
		_level1_push_signal_sent = true
		_level1_waiting_push_click = false
		_set_push_button_highlight(false)
	_update_ui()
	queue_redraw()


func _try_move(dir: Vector2i) -> bool:
	var target: Vector2i = _player_pos + dir
	if not _board_occupancy_service.is_walkable_for_player(_level, _walls, _boxes, _enemies, target):
		_status_message = _loc("该方向不可移动，请换一个方向。", "You cannot move in that direction. Try another one.")
		return false
	_player_pos = target
	_facing_dir = dir
	if _level_index == 0 and _phase == Phase.MOVE and not _level1_moved_once:
		_level1_moved_once = true
	return true


func _enqueue_action(action_type: String, payload: Dictionary) -> void:
	var use_fast: bool = _quick_channel_mode_fast
	var delay: int = _compute_delay(_player_pos)
	if use_fast:
		delay = 1
	else:
		delay = maxi(1, delay)

	var execute_turn: int = _turn + delay
	var cmd_id: int = _queue.enqueue_command(action_type, payload, _turn, execute_turn, use_fast)

	if delay == 1:
		_status_message = _loc(
			"已下达 #%d：1 回合到达。你再移动 1 次后，会在下一次结算执行。",
			"Issued #%d: arrives in 1 turn. After 1 more move, it executes in the next resolve.",
			[cmd_id]
		)
	else:
		_status_message = _loc(
			"已下达 #%d：%d 回合到达（预计 T%d 执行）。",
			"Issued #%d: arrives in %d turns (expected at T%d).",
			[cmd_id, delay, execute_turn]
		)


func _resolve_turn() -> void:
	_phase = Phase.RESOLVE

	var due: Array[Dictionary] = _queue.pop_due_commands(_turn)
	var merged_due: Array[Dictionary] = CommandMergeServiceScript.merge_due_commands(due, _turn)
	var released_signal_text: String = _build_released_signal_text(merged_due)
	_resolve_range_entries = merged_due.duplicate(true)
	_resolve_range_visible = not _resolve_range_entries.is_empty()
	_clear_selected_target_preview()
	if _resolve_range_visible:
		queue_redraw()
		await _wait_action_gap(RESOLVE_PREVIEW_GAP)
		_resolve_range_visible = false
		queue_redraw()

	for i in range(merged_due.size()):
		var entry: Dictionary = merged_due[i]
		await _execute_due_entry(entry)
		if i < merged_due.size() - 1:
			var next_entry: Dictionary = merged_due[i + 1]
			if _should_wait_between_entries(entry, next_entry):
				await _wait_action_gap(RESOLVE_ENTRY_GAP)

	if not _level_completed and not _level_failed:
		await _execute_enemy_move_phase()

	_process_pulse_tiles()
	_check_win_condition()
	_resolve_range_entries.clear()
	_resolve_range_visible = false
	_clear_selected_target_preview()

	if _has_turn_limit:
		_turns_left -= 1
		if not _level_completed and _turns_left <= 0:
			_level_failed = true
			_status_message = _loc("回合耗尽，任务失败。按 R 重试。", "Out of turns, objective failed. Press R to retry.")

	if _level_completed:
		_phase = Phase.LEVEL_END
		if not _win_sfx_played_this_level:
			_play_win_sfx()
			_win_sfx_played_this_level = true
		_status_message = _loc("关卡完成！", "Level Complete!")
		var has_next_level: bool = _level_index < _levels.size() - 1
		_hud.show_level_complete_overlay(
			_current_level_display_name(),
			has_next_level,
			_level_complete_note_for_current_level()
		)
	elif _level_failed:
		_phase = Phase.LEVEL_END
		_hud.hide_level_complete_overlay()
		# 保留前面的失败原因，不覆盖。
	else:
		_phase = Phase.COMMAND
		_hud.hide_level_complete_overlay()
		_reset_signal_send_limits()
		if released_signal_text != "":
			_status_message = _loc("执行信号：%s", "Executing Signals: %s", [released_signal_text])
		else:
			_status_message = _loc("本回合未发送信号，可继续下令。", "No signals were sent this turn. You may continue issuing commands.")
		_schedule_level1_tutorial_overlays_after_resolve()

	_update_ui()
	queue_redraw()


func _execute_due_entry(entry: Dictionary) -> void:
	var action_type: String = String(entry.get("type", ""))
	var stack_count: int = maxi(1, int(entry.get("stack_count", 1)))
	var source_ids: Array = entry.get("source_ids", [])
	var is_merged: bool = stack_count > 1

	match action_type:
		"attack_a":
			await _execute_attack_a_stack(stack_count, is_merged)
		"bash_b":
			_play_bash_sfx()
			await _execute_bash_b_stack(stack_count, is_merged)
		"push":
			await _execute_push_stack(stack_count, is_merged)
		"delete_oldest":
			_execute_delete_stack(stack_count, is_merged)
		"combo_attack_ring":
			_execute_combo_attack_ring()
		"combo_bash_ring":
			_play_bash_sfx()
			_execute_combo_bash_ring()
		"combo_attack_bash":
			await _execute_combo_attack_bash()
		"combo_attack_push":
			await _execute_combo_attack_push()
		"combo_bash_push":
			await _execute_combo_bash_push()
		"combo_push_push":
			await _execute_combo_push_push()
		_:
			if is_merged:
				_status_message = _loc(
					"融合触发：%s x%d（来源 #%s），当前未定义执行逻辑。",
					"Merge Triggered: %s x%d (source #%s), execution logic not defined yet.",
					[action_type, stack_count, _ids_to_text(source_ids)]
				)
			else:
				_status_message = _loc("未知指令类型：%s", "Unknown command type: %s", [action_type])


func _build_released_signal_text(entries: Array[Dictionary]) -> String:
	if entries.is_empty():
		return ""

	var parts: Array[String] = []
	for entry in entries:
		parts.append(_entry_to_signal_code(entry))

	return ";".join(parts)


func _entry_to_signal_code(entry: Dictionary) -> String:
	var action_type: String = String(entry.get("type", ""))
	var stack_count: int = maxi(1, int(entry.get("stack_count", 1)))
	var base_code: String = "?"

	match action_type:
		"attack_a":
			base_code = "A"
		"bash_b":
			base_code = "B"
		"push":
			base_code = "P"
		"combo_attack_ring":
			base_code = "A+A"
		"combo_bash_ring":
			base_code = "B+B"
		"combo_attack_bash":
			base_code = "A+B"
		"combo_attack_push":
			base_code = "A+P"
		"combo_bash_push":
			base_code = "B+P"
		"combo_push_push":
			base_code = "P+P"
		"delete_oldest":
			base_code = "DEL"
		_:
			base_code = "?"

	if stack_count > 1 and base_code in ["A", "B", "P", "DEL"]:
		return "%s×%d" % [base_code, stack_count]

	return base_code


# 攻击A：十字1格，目标选择与规则优先级一致。
func _execute_attack_a_stack(stack_count: int, is_merged: bool) -> void:
	var result: Dictionary = await _action_execution_service.execute_attack_a_stack(
		stack_count,
		is_merged,
		Callable(self, "_execute_attack_a_once"),
		Callable(self, "_wait_action_gap"),
		STACK_ACTION_GAP
	)
	_status_message = String(result.get("status_message", ""))


# 击退B：十字1格，命中敌人后尝试推远一格。
func _execute_bash_b_stack(stack_count: int, is_merged: bool) -> void:
	var result: Dictionary = await _action_execution_service.execute_bash_b_stack(
		stack_count,
		is_merged,
		Callable(self, "_execute_bash_b_once"),
		Callable(self, "_wait_action_gap"),
		STACK_ACTION_GAP
	)
	_status_message = String(result.get("status_message", ""))


# A+A：攻击周围8格。
func _execute_combo_attack_ring() -> void:
	var result: Dictionary = _action_execution_service.execute_combo_attack_ring(
		_player_pos,
		_board_tactics_service,
		Callable(self, "_spawn_attack_ring_fx"),
		Callable(self, "_hit_enemy_ring_at")
	)
	_status_message = String(result.get("status_message", ""))


# B+B：周围8格目标都按对应方向推1格。
func _execute_combo_bash_ring() -> void:
	var result: Dictionary = _action_execution_service.execute_combo_bash_ring(
		_player_pos,
		_board_tactics_service,
		Callable(self, "_enemy_index_at"),
		Callable(self, "_try_push_enemy_one_step_from_cell"),
		Callable(self, "_box_index_at"),
		Callable(self, "_try_push_box_one_step_from_cell"),
		Callable(self, "_spawn_bash_ring_fx")
	)
	_status_message = String(result.get("status_message", ""))


# A+B：先攻击，再击退。
func _execute_combo_attack_bash() -> void:
	var result: Dictionary = await _action_execution_service.execute_combo_attack_bash(
		Callable(self, "_execute_attack_ab_once"),
		Callable(self, "_wait_action_gap"),
		COMBO_ATTACK_BASH_STEP_GAP,
		Callable(self, "_execute_bash_charge_in_dir")
	)
	_status_message = String(result.get("status_message", ""))


# A+P：先触发推箱，再结算攻击段伤害。
func _execute_combo_attack_push() -> void:
	var result: Dictionary = await _push_flow_service.execute_combo_attack_push(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies,
		_rng,
		_board_tactics_service,
		_enemy_interaction_service,
		Callable(self, "_hit_enemy_push_at"),
		Callable(self, "_enemy_index_at"),
		Callable(self, "_apply_squeeze_damage_at"),
		Callable(self, "_force_kill_enemy_at"),
		Callable(self, "_spawn_enemy_hit_fx"),
		Callable(self, "_show_selected_target_preview"),
		Callable(self, "_spawn_attack_slash_fx"),
		Callable(self, "_spawn_attack_push_mark_fx"),
		Callable(self, "_wait_action_gap"),
		COMBO_ATTACK_PUSH_STEP_GAP,
		Callable(self, "_start_push_animation"),
		Callable(self, "_is_push_anim_active"),
		Callable(self, "_wait_next_frame")
	)
	_status_message = String(result.get("status_message", ""))


# B+P：随机选相邻箱子沿直线推进到撞墙，撞敌不停车并触发侧向挤压。
func _execute_combo_bash_push() -> void:
	var result: Dictionary = await _push_flow_service.execute_combo_bash_push(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies,
		_rng,
		_board_tactics_service,
		_enemy_interaction_service,
		Callable(self, "_execute_bash_b_once"),
		Callable(self, "_apply_squeeze_damage_at"),
		Callable(self, "_force_kill_enemy_at"),
		Callable(self, "_spawn_enemy_hit_fx"),
		Callable(self, "_spawn_bash_push_trail_fx"),
		Callable(self, "_start_push_animation"),
		Callable(self, "_is_push_anim_active"),
		Callable(self, "_wait_next_frame")
	)
	_status_message = String(result.get("status_message", ""))


# P+P：双段推进；遇墙可穿过并继续前进一段。
func _execute_combo_push_push() -> void:
	var result: Dictionary = await _push_flow_service.execute_combo_push_push(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies,
		_board_tactics_service,
		_enemy_interaction_service,
		_rng,
		Callable(self, "_apply_squeeze_damage_at"),
		Callable(self, "_force_kill_enemy_at"),
		Callable(self, "_spawn_enemy_hit_fx"),
		Callable(self, "_start_push_animation_pp"),
		Callable(self, "_is_push_anim_active"),
		Callable(self, "_wait_next_frame")
	)
	_status_message = String(result.get("status_message", ""))


func _execute_attack_a_once() -> Dictionary:
	return await _action_execution_service.execute_attack_a_once(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies,
		_rng,
		_board_tactics_service,
		Callable(self, "_hit_enemy_attack_a_at"),
		Callable(self, "_spawn_attack_slash_fx"),
		Callable(self, "_show_selected_target_preview")
	)


func _execute_attack_ab_once() -> Dictionary:
	return await _action_execution_service.execute_attack_a_once(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies,
		_rng,
		_board_tactics_service,
		Callable(self, "_hit_enemy_bash_attack_at"),
		Callable(self, "_spawn_attack_slash_fx"),
		Callable(self, "_show_selected_target_preview")
	)


func _execute_bash_b_once() -> Dictionary:
	return await _action_execution_service.execute_bash_b_once(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies,
		_rng,
		_board_tactics_service,
		Callable(self, "_execute_bash_b_in_dir"),
		Callable(self, "_show_selected_target_preview")
	)


func _execute_bash_b_in_dir(dir: Vector2i) -> Dictionary:
	return _action_execution_service.execute_bash_b_in_dir(
		_player_pos,
		dir,
		_enemy_interaction_service,
		_enemies,
		_level,
		_walls,
		_boxes,
		Callable(self, "_spawn_bash_strike_fx")
	)


# A+B 专用：仅对相邻敌人生效，命中后沿方向持续推到撞墙/阻挡，途中遇敌复用侧向挤压。
func _execute_bash_charge_in_dir(dir: Vector2i) -> Dictionary:
	return _action_execution_service.execute_bash_charge_in_dir(
		_player_pos,
		dir,
		_enemy_interaction_service,
		_enemies,
		_level,
		_walls,
		_boxes,
		_board_tactics_service,
		_rng,
		Callable(self, "_apply_squeeze_damage_at"),
		Callable(self, "_apply_squeeze_damage_at"),
		Callable(self, "_force_kill_enemy_at"),
		Callable(self, "_spawn_enemy_hit_fx"),
		Callable(self, "_spawn_bash_push_trail_fx"),
		Callable(self, "_spawn_bash_strike_fx")
	)

func _hit_enemy_at(cell: Vector2i) -> int:
	return _hit_enemy_attack_a_at(cell)


# 普攻 A 命中：单次 1 点伤害。
func _hit_enemy_attack_a_at(cell: Vector2i) -> int:
	return _apply_enemy_damage_at(cell, DMG_ATTACK_A)


# A+A 环斩命中：单次 2 点伤害。
func _hit_enemy_ring_at(cell: Vector2i) -> int:
	return _apply_enemy_damage_at(cell, DMG_ATTACK_RING)


# A+P 攻击段命中：单次 2 点伤害。
func _hit_enemy_push_at(cell: Vector2i) -> int:
	return _apply_enemy_damage_at(cell, DMG_ATTACK_PUSH)


# A+B 攻击段命中：单次 2 点伤害。
func _hit_enemy_bash_attack_at(cell: Vector2i) -> int:
	return _apply_enemy_damage_at(cell, DMG_ATTACK_BASH)


# 挤压伤害统一入口：每次有效位移触发 1 点。
func _apply_squeeze_damage_at(cell: Vector2i) -> int:
	return _apply_enemy_damage_at(cell, DMG_SQUEEZE)


# 角落无法挤开时的特例击杀：直接移除敌人与对应 HP。
func _force_kill_enemy_at(cell: Vector2i) -> bool:
	var enemy_idx: int = _enemy_index_at(cell)
	if enemy_idx == -1:
		return false
	_remove_enemy_runtime_at(enemy_idx)
	return true


# 统一敌人受伤入口：先扣血，HP<=0 时再移除。
func _apply_enemy_damage_at(cell: Vector2i, damage: int) -> int:
	if damage <= 0:
		return 0
	var enemy_idx: int = _enemy_index_at(cell)
	if enemy_idx == -1:
		return 0
	if enemy_idx >= _enemy_hps.size():
		return 0
	_play_hit_sfx()
	_enemy_hps[enemy_idx] = maxi(0, int(_enemy_hps[enemy_idx]) - damage)
	if enemy_idx < _enemy_states.size():
		_enemy_states[enemy_idx]["hp"] = _enemy_hps[enemy_idx]
	_spawn_enemy_hit_fx(cell)
	if _enemy_hps[enemy_idx] <= 0:
		_remove_enemy_runtime_at(enemy_idx)
	return 1


func _enemy_index_at(cell: Vector2i) -> int:
	return _enemy_interaction_service.enemy_index_at(_enemies, cell)


func _try_push_enemy_one_step_from_cell(source: Vector2i, dir: Vector2i) -> bool:
	return _enemy_interaction_service.try_push_enemy_one_step(
		_enemies,
		_level,
		_walls,
		_boxes,
		_player_pos,
		source,
		dir
	)


func _try_push_box_one_step_from_cell(source: Vector2i, dir: Vector2i) -> bool:
	var box_idx: int = _box_index_at(source)
	if box_idx == -1:
		return false
	var target: Vector2i = source + dir
	if not _board_tactics_service.can_move_box_to_cell(target, _level, _walls, _boxes, _player_pos):
		return false
	if _enemy_index_at(target) != -1:
		return false
	_boxes[box_idx] = target
	return true


func _execute_push_stack(stack_count: int, is_merged: bool) -> void:
	var result: Dictionary = await _push_flow_service.execute_push_stack(
		stack_count,
		is_merged,
		Callable(self, "_try_push_adjacent_box_animated")
	)
	if bool(result.get("override_status", false)):
		_status_message = String(result.get("status_message", ""))


func _execute_delete_stack(stack_count: int, is_merged: bool) -> void:
	var removed_ids: Array[int] = []
	for _i in range(stack_count):
		var removed: Dictionary = _queue.delete_oldest_future_command(_turn)
		if removed.is_empty():
			break
		removed_ids.append(int(removed.get("id", 0)))

	if not is_merged:
		if removed_ids.is_empty():
			_status_message = _loc("删除指令执行：无可删除目标。", "Delete executed: no removable target.")
		else:
			_status_message = _loc("删除指令执行：移除 #%d。", "Delete executed: removed #%d.", [int(removed_ids[0])])
		return

	if removed_ids.is_empty():
		_status_message = _loc("融合触发：删除最早 x%d，未找到可删除目标。", "Merge Triggered: delete earliest x%d, no removable target found.", [stack_count])
	else:
		_status_message = _loc(
			"融合触发：删除最早 x%d，实际删除 %d 条（#%s）。",
			"Merge Triggered: delete earliest x%d, actually removed %d entries (#%s).",
			[stack_count, removed_ids.size(), _ids_to_text(removed_ids)]
		)


func _ids_to_text(ids: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for id_value in ids:
		parts.append(str(id_value))
	return ",".join(parts)


func _execute_command(command: Dictionary) -> void:
	_execute_due_entry({
		"type": String(command.get("type", "")),
		"stack_count": 1,
		"source_ids": [int(command.get("id", 0))],
	})


func _try_push_box(dir: Vector2i) -> bool:
	if dir == Vector2i.ZERO:
		return false

	var source: Vector2i = _player_pos + dir
	var target: Vector2i = source + dir
	var box_idx: int = _board_occupancy_service.box_index_at(_boxes, source)
	if box_idx == -1:
		return false
	if not _board_occupancy_service.is_walkable_for_box(_level, _walls, _boxes, _enemies, _player_pos, target):
		return false

	_boxes[box_idx] = target
	return true


# 推箱为“交互指令”：到达执行时，只要玩家与箱子相邻即可推动。
func _try_push_adjacent_box(write_status: bool = true) -> bool:
	var candidate_dirs: Array[Vector2i] = _board_occupancy_service.get_push_candidate_dirs(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies
	)

	if candidate_dirs.is_empty():
		if write_status:
			_status_message = _loc("指令执行失败：你当前不在可推动箱子的相邻位置。", "Command failed: you are not adjacent to a pushable box.")
		return false

	if candidate_dirs.size() > 1:
		if write_status:
			_status_message = _loc("指令执行失败：相邻可推动目标超过 1 个，无法自动判定。", "Command failed: more than one adjacent push target, cannot auto-resolve.")
		return false

	return _try_push_box(candidate_dirs[0])


# 推箱动画执行：先短暂停顿，再让箱体滑动，最后提交格子坐标。
func _try_push_adjacent_box_animated(write_status: bool = true) -> bool:
	var candidate_dirs: Array[Vector2i] = _board_occupancy_service.get_push_candidate_dirs(
		_player_pos,
		_level,
		_walls,
		_boxes,
		_enemies
	)

	if candidate_dirs.is_empty():
		if write_status:
			_status_message = _loc("指令执行失败：你当前不在可推动箱子的相邻位置。", "Command failed: you are not adjacent to a pushable box.")
		return false

	if candidate_dirs.size() > 1:
		if write_status:
			_status_message = _loc("指令执行失败：相邻可推动目标超过 1 个，无法自动判定。", "Command failed: more than one adjacent push target, cannot auto-resolve.")
		return false

	var dir: Vector2i = candidate_dirs[0]
	var source: Vector2i = _player_pos + dir
	var target: Vector2i = source + dir
	var box_idx: int = _box_index_at(source)
	if box_idx == -1:
		return false
	if not _board_occupancy_service.is_walkable_for_box(_level, _walls, _boxes, _enemies, _player_pos, target):
		if write_status:
			_status_message = _loc("指令执行失败：目标格被阻挡，无法推动。", "Command failed: target tile is blocked and cannot be pushed into.")
		return false

	_start_push_animation(box_idx, source, target)
	while bool(_push_anim.get("active", false)):
		await get_tree().process_frame
	return true


func _is_push_anim_active() -> bool:
	return bool(_push_anim.get("active", false))


func _wait_next_frame() -> void:
	await get_tree().process_frame


# 选中目标预览：将范围收束到单格并短暂停留，便于玩家确认选中结果。
func _show_selected_target_preview(kind: String, cell: Vector2i) -> void:
	if not _in_bounds(cell):
		return
	_resolve_range_visible = false
	_selected_target_visible = true
	_selected_target_cell = cell
	_selected_target_kind = kind
	queue_redraw()
	await _wait_action_gap(TARGET_LOCK_PREVIEW_GAP)
	_selected_target_visible = false
	queue_redraw()


func _clear_selected_target_preview() -> void:
	_selected_target_visible = false


# 敌人阶段：在玩家结算后执行，按“移动 -> 预警 -> 攻击”链路结算。
func _execute_enemy_move_phase() -> String:
	if _enemies.is_empty():
		return ""

	await _wait_action_gap(ENEMY_PHASE_PRE_GAP)
	var move_plan: Array[Dictionary] = _build_enemy_move_plan()
	if move_plan.is_empty():
		await _wait_action_gap(ENEMY_PHASE_POST_GAP)
		return _loc("敌人阶段：本回合无可执行移动。", "Enemy Phase: no available move this turn.")

	var moved_count: int = 0
	var hold_count: int = 0
	var prepare_count: int = 0
	var stagger_count: int = 0
	var attack_count: int = 0
	var attack_hit_count: int = 0
	var attack_total_damage: int = 0
	var push_count: int = 0

	for i in range(move_plan.size()):
		var move_entry: Dictionary = move_plan[i]
		var enemy_idx: int = int(move_entry.get("enemy_idx", -1))
		if enemy_idx < 0 or enemy_idx >= _enemies.size():
			continue

		var enemy_type: String = _enemy_type_at(enemy_idx)

		var from_cell: Vector2i = Vector2i(move_entry.get("from", _enemies[enemy_idx]))
		var to_cell: Vector2i = Vector2i(move_entry.get("to", from_cell))
		var attack: Dictionary = move_entry.get("attack", {})
		var attack_enabled: bool = bool(attack.get("enabled", false))
		var push: Dictionary = move_entry.get("push", {})
		var push_enabled: bool = bool(push.get("enabled", false))
		var staggered: bool = bool(move_entry.get("staggered", false))
		var prepare_attack: bool = bool(move_entry.get("prepare_attack", false))
		var prepare_push: bool = bool(move_entry.get("prepare_push", false))

		if staggered:
			stagger_count += 1
			hold_count += 1
			if i < move_plan.size() - 1:
				await _wait_action_gap(ENEMY_MOVE_STEP_GAP)
			continue

		if from_cell == to_cell and not attack_enabled and not push_enabled and not prepare_attack and not prepare_push:
			hold_count += 1

		if from_cell == to_cell:
			if enemy_idx < _enemy_states.size():
				_enemy_states[enemy_idx]["cell"] = from_cell
		else:
			moved_count += 1
			await _animate_enemy_move_step(enemy_idx, from_cell, to_cell)

		if attack_enabled:
			attack_count += 1
			var attack_target: Vector2i = Vector2i(attack.get("target_cell", _player_pos))
			var attack_damage: int = int(attack.get("damage", 1))
			await _show_enemy_attack_preview(to_cell, attack_target, attack_damage)
			var attack_result: Dictionary = _execute_enemy_attack(enemy_idx, attack_target, attack_damage)
			var attack_hit: bool = bool(attack_result.get("hit", false))
			if enemy_type == "melee":
				_set_enemy_attack_stagger(enemy_idx, ENEMY_ATTACK_STAGGER_TURNS)
			if attack_hit:
				attack_hit_count += 1
				attack_total_damage += int(attack_result.get("damage", 0))
				await _wait_action_gap(ENEMY_ATTACK_HIT_GAP)
			if _level_failed:
				break
		elif push_enabled:
			var push_source: Vector2i = Vector2i(push.get("source_cell", to_cell))
			var push_dir: Vector2i = Vector2i(push.get("dir", Vector2i.ZERO))
			var push_result: Dictionary = await _execute_enemy_push(push_source, push_dir)
			if bool(push_result.get("success", false)):
				push_count += 1
		else:
			_mark_enemy_attack_miss(enemy_idx)

		if prepare_attack or prepare_push:
			prepare_count += 1

		if enemy_type == "melee":
			_mark_enemy_retreat_boost_if_adjacent(enemy_idx)

		if i < move_plan.size() - 1:
			await _wait_action_gap(ENEMY_MOVE_STEP_GAP)
			if attack_enabled or push_enabled:
				await _wait_action_gap(ENEMY_ATTACK_STEP_GAP)

	await _wait_action_gap(ENEMY_PHASE_POST_GAP)
	_sync_enemy_nodes_from_runtime_state()

	if moved_count <= 0 and attack_count <= 0 and push_count <= 0 and prepare_count <= 0 and stagger_count <= 0:
		return _loc("敌人阶段：%d 个敌人待机。", "Enemy Phase: %d enemies held position.", [hold_count])

	var parts: Array[String] = []
	if moved_count > 0:
		parts.append(_loc("移动 %d", "Moved %d", [moved_count]))
	if attack_count > 0:
		parts.append(_loc(
			"攻击 %d（命中 %d，伤害 %d）",
			"Attack %d (Hit %d, DMG %d)",
			[attack_count, attack_hit_count, attack_total_damage]
		))
	if push_count > 0:
		parts.append(_loc("推箱 %d", "Push %d", [push_count]))
	if prepare_count > 0:
		parts.append(_loc("蓄力 %d", "Charge %d", [prepare_count]))
	if stagger_count > 0:
		parts.append(_loc("僵直 %d", "Stagger %d", [stagger_count]))
	if hold_count > 0:
		parts.append(_loc("待命 %d", "Idle %d", [hold_count]))

	return _loc("敌人阶段：%s", "Enemy Phase: %s", [", ".join(parts)])


# 规划敌人移动：每个敌人每回合最多移动 1 格。
func _build_enemy_move_plan() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	if _enemies.is_empty():
		return plan

	var planned_positions: Array[Vector2i] = _copy_cells(_enemies)
	for enemy_idx in range(planned_positions.size()):
		var source_cell: Vector2i = planned_positions[enemy_idx]
		var enemy_type: String = _enemy_type_at(enemy_idx)

		if enemy_type == "melee" and _consume_enemy_attack_stagger(enemy_idx):
			plan.append({
				"enemy_idx": enemy_idx,
				"from": _enemies[enemy_idx],
				"to": source_cell,
				"mode": "stagger",
				"attack": {"enabled": false},
				"push": {"enabled": false},
				"prepare_attack": false,
				"prepare_push": false,
				"staggered": true,
			})
			continue

		var move_candidates: Array[Vector2i] = _collect_enemy_move_candidates(enemy_idx, source_cell, planned_positions)
		if enemy_type == "pusher":
			var pusher_entry: Dictionary = _plan_pusher_move_entry(enemy_idx, source_cell, move_candidates)
			var pusher_target: Vector2i = Vector2i(pusher_entry.get("to", source_cell))
			if pusher_target != source_cell and not _contains_cell(move_candidates, pusher_target):
				pusher_target = source_cell
				pusher_entry["to"] = source_cell
				pusher_entry["mode"] = "hold"
			planned_positions[enemy_idx] = pusher_target
			plan.append(pusher_entry)
			continue

		var has_attack_intent: bool = false
		if enemy_idx < _enemy_states.size():
			has_attack_intent = bool(_enemy_states[enemy_idx].get("attack_intent", false))

		var mode: String = "hold"
		var target_cell: Vector2i = source_cell
		var attack: Dictionary = {"enabled": false}
		var prepare_attack: bool = false
		# 攻击意图在“本回合移动完成后”再判定，符合“先移动再决定下回合是否攻击”。

		if has_attack_intent:
			var forced_move: Dictionary = _plan_enemy_forced_approach_move(source_cell, move_candidates)
			mode = String(forced_move.get("mode", "intent_attack"))
			target_cell = Vector2i(forced_move.get("target", source_cell))
			if target_cell != source_cell and not _contains_cell(move_candidates, target_cell):
				target_cell = source_cell

			# 若本回合无法继续逼近，则退回常规加权移动（贴近时远离权重更高），避免原地卡死。
			if target_cell == source_cell:
				var fallback_decision: Dictionary = _plan_enemy_move_for_index(enemy_idx, source_cell, move_candidates)
				mode = String(fallback_decision.get("mode", "hold"))
				target_cell = Vector2i(fallback_decision.get("target", source_cell))
				if target_cell != source_cell and not _contains_cell(move_candidates, target_cell):
					target_cell = source_cell
					mode = "hold"

			# 执行攻击前必须先移动；原地不允许直接攻击。
			if target_cell != source_cell:
				attack = _plan_committed_attack_for_index(enemy_idx, target_cell)
			else:
				attack = {"enabled": false}
			_set_enemy_attack_intent(enemy_idx, false)
		else:
			var decision: Dictionary = _plan_enemy_move_for_index(enemy_idx, source_cell, move_candidates)
			mode = String(decision.get("mode", "hold"))
			target_cell = Vector2i(decision.get("target", source_cell))
			if not _contains_cell(move_candidates, target_cell):
				target_cell = source_cell
				mode = "hold"

			var post_move_positions: Array[Vector2i] = _copy_cells(planned_positions)
			post_move_positions[enemy_idx] = target_cell
			if _should_enemy_prepare_attack_after_move(enemy_idx, target_cell, post_move_positions):
				prepare_attack = true
				_set_enemy_attack_intent(enemy_idx, true)
			else:
				_set_enemy_attack_intent(enemy_idx, false)

		planned_positions[enemy_idx] = target_cell
		plan.append({
			"enemy_idx": enemy_idx,
			"from": _enemies[enemy_idx],
			"to": target_cell,
			"mode": mode,
			"attack": attack,
			"push": {"enabled": false},
			"prepare_attack": prepare_attack,
			"prepare_push": false,
			"staggered": false,
		})

	return plan


func _collect_enemy_move_candidates(
	enemy_idx: int,
	source_cell: Vector2i,
	planned_positions: Array[Vector2i]
) -> Array[Vector2i]:
	var candidates: Array[Vector2i] = []
	var dirs_4: Array[Vector2i] = [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.LEFT,
	]

	for dir in dirs_4:
		var target: Vector2i = source_cell + dir
		if not _in_bounds(target):
			continue
		if _contains_cell(_walls, target):
			continue
		if _contains_cell(_boxes, target):
			continue
		if target == _player_pos:
			continue

		var blocked_by_enemy: bool = false
		for other_idx in range(planned_positions.size()):
			if other_idx == enemy_idx:
				continue
			if planned_positions[other_idx] == target:
				blocked_by_enemy = true
				break
		if blocked_by_enemy:
			continue

		candidates.append(target)

	return candidates


func _plan_enemy_move_for_index(
	enemy_idx: int,
	source_cell: Vector2i,
	move_candidates: Array[Vector2i]
) -> Dictionary:
	if move_candidates.is_empty():
		return {
			"mode": "hold",
			"target": source_cell,
		}

	if enemy_idx < _enemy_nodes.size():
		var enemy_node: Node2D = _enemy_nodes[enemy_idx]
		if is_instance_valid(enemy_node) and enemy_node.has_method("plan_move_cell"):
			var runtime_state: Dictionary = {}
			if enemy_idx < _enemy_states.size():
				runtime_state = _enemy_states[enemy_idx].duplicate(true)
			var decision_variant: Variant = enemy_node.call(
				"plan_move_cell",
				source_cell,
				_player_pos,
				move_candidates,
				_rng,
				runtime_state
			)
			if decision_variant is Dictionary:
				_consume_enemy_retreat_boost(enemy_idx)
				return decision_variant

	_consume_enemy_retreat_boost(enemy_idx)
	return _fallback_enemy_move_decision(source_cell, move_candidates)


func _should_enemy_prepare_attack_after_move(
	enemy_idx: int,
	moved_cell: Vector2i,
	planned_positions: Array[Vector2i]
) -> bool:
	var distance_to_player: int = _enemy_distance_between(moved_cell, _player_pos)
	if distance_to_player == 1:
		return true
	if distance_to_player != 2:
		return false
	var next_move_candidates: Array[Vector2i] = _collect_enemy_move_candidates(enemy_idx, moved_cell, planned_positions)
	for candidate in next_move_candidates:
		if _enemy_distance_between(candidate, _player_pos) == 1:
			return true
	return false


func _plan_enemy_forced_approach_move(source_cell: Vector2i, move_candidates: Array[Vector2i]) -> Dictionary:
	if move_candidates.is_empty():
		return {
			"mode": "intent_attack",
			"target": source_cell,
		}

	var current_distance: int = _enemy_distance_to_player(source_cell)
	var min_distance: int = _enemy_distance_to_player(move_candidates[0])
	for candidate in move_candidates:
		var dist: int = _enemy_distance_to_player(candidate)
		min_distance = mini(min_distance, dist)

	if min_distance >= current_distance:
		return {
			"mode": "intent_attack",
			"target": source_cell,
		}

	var filtered: Array[Vector2i] = []
	for candidate in move_candidates:
		if _enemy_distance_to_player(candidate) == min_distance:
			filtered.append(candidate)

	if filtered.is_empty():
		return {
			"mode": "intent_attack",
			"target": source_cell,
		}

	return {
		"mode": "intent_attack",
		"target": filtered[_rng.randi_range(0, filtered.size() - 1)],
	}


func _plan_committed_attack_for_index(enemy_idx: int, attacker_cell: Vector2i) -> Dictionary:
	if _enemy_distance_between(attacker_cell, _player_pos) == 1:
		return {
			"enabled": true,
			"target_cell": _player_pos,
			"damage": _enemy_predict_damage(enemy_idx),
		}

	return {
		"enabled": true,
		"target_cell": _pick_random_cross_attack_target(attacker_cell),
		"damage": _enemy_predict_damage(enemy_idx),
	}


# 推箱敌人规划：距离箱子 2 时进入“下回合推箱”准备，距离 1 时优先远离。
func _plan_pusher_move_entry(
	enemy_idx: int,
	source_cell: Vector2i,
	move_candidates: Array[Vector2i]
) -> Dictionary:
	var base_entry: Dictionary = {
		"enemy_idx": enemy_idx,
		"from": _enemies[enemy_idx],
		"to": source_cell,
		"mode": "hold",
		"attack": {"enabled": false},
		"push": {"enabled": false},
		"prepare_attack": false,
		"prepare_push": false,
		"staggered": false,
	}

	var box_info: Dictionary = _pick_closest_box_to_enemy(source_cell)
	if box_info.is_empty():
		_set_enemy_push_intent(enemy_idx, false)
		return base_entry

	var box_cell: Vector2i = Vector2i(box_info.get("box_cell", source_cell))
	var distance_to_box: int = _enemy_distance_between(source_cell, box_cell)
	var box_pushable: bool = _is_box_away_pushable(box_cell)
	var has_push_intent: bool = false
	if enemy_idx < _enemy_states.size():
		has_push_intent = bool(_enemy_states[enemy_idx].get("push_intent", false))

	if not box_pushable:
		_set_enemy_push_intent(enemy_idx, false)
		var roam_target: Vector2i = _pick_pusher_reposition_target(source_cell, move_candidates, box_cell)
		if roam_target != source_cell:
			base_entry["to"] = roam_target
			base_entry["mode"] = "reposition"
		return base_entry

	if has_push_intent:
		var committed_push: Dictionary = _build_pusher_push_intent_plan(source_cell, move_candidates, box_cell)
		if bool(committed_push.get("enabled", false)):
			_set_enemy_push_intent(enemy_idx, false)
			base_entry["to"] = Vector2i(committed_push.get("to", source_cell))
			base_entry["mode"] = "intent_push"
			base_entry["push"] = committed_push
			return base_entry
		_set_enemy_push_intent(enemy_idx, false)

	if distance_to_box == 1:
		var retreat_target: Vector2i = _pick_distance_extreme_target(move_candidates, box_cell, false)
		if retreat_target != source_cell:
			base_entry["to"] = retreat_target
			base_entry["mode"] = "retreat"
			if _enemy_distance_between(retreat_target, box_cell) == 2:
				# 远离后若正好进入“距离 2”，本回合直接记为准备态，下一回合立刻执行推箱。
				_set_enemy_push_intent(enemy_idx, true)
				base_entry["prepare_push"] = true
			else:
				_set_enemy_push_intent(enemy_idx, false)
		else:
			_set_enemy_push_intent(enemy_idx, false)
		return base_entry

	if distance_to_box == 2:
		var can_prepare_push: bool = bool(_build_pusher_push_intent_plan(source_cell, move_candidates, box_cell).get("enabled", false))
		if can_prepare_push:
			_set_enemy_push_intent(enemy_idx, true)
			base_entry["prepare_push"] = true
			return base_entry
		_set_enemy_push_intent(enemy_idx, false)
		var reposition_target: Vector2i = _pick_pusher_reposition_target(source_cell, move_candidates, box_cell)
		if reposition_target != source_cell:
			base_entry["to"] = reposition_target
			base_entry["mode"] = "reposition"
		return base_entry

	var approach_target: Vector2i = _pick_distance_extreme_target(move_candidates, box_cell, true)
	if approach_target != source_cell:
		base_entry["to"] = approach_target
		base_entry["mode"] = "approach"
	return base_entry


func _pick_closest_box_to_enemy(enemy_cell: Vector2i) -> Dictionary:
	if _boxes.is_empty():
		return {}

	var best_index: int = 0
	var best_cell: Vector2i = _boxes[0]
	var best_dist: int = _enemy_distance_between(enemy_cell, best_cell)
	var best_goal_dist: int = _distance_to_nearest_goal(best_cell)

	for i in range(1, _boxes.size()):
		var cell: Vector2i = _boxes[i]
		var dist: int = _enemy_distance_between(enemy_cell, cell)
		var goal_dist: int = _distance_to_nearest_goal(cell)
		if dist < best_dist or (dist == best_dist and goal_dist < best_goal_dist):
			best_index = i
			best_cell = cell
			best_dist = dist
			best_goal_dist = goal_dist

	return {
		"box_index": best_index,
		"box_cell": best_cell,
		"distance": best_dist,
	}


func _pick_distance_extreme_target(
	move_candidates: Array[Vector2i],
	anchor_cell: Vector2i,
	pick_nearest: bool
) -> Vector2i:
	if move_candidates.is_empty():
		return anchor_cell

	var desired_dist: int = _enemy_distance_between(move_candidates[0], anchor_cell)
	for candidate in move_candidates:
		var dist: int = _enemy_distance_between(candidate, anchor_cell)
		if pick_nearest:
			desired_dist = mini(desired_dist, dist)
		else:
			desired_dist = maxi(desired_dist, dist)

	var filtered: Array[Vector2i] = []
	for candidate in move_candidates:
		if _enemy_distance_between(candidate, anchor_cell) == desired_dist:
			filtered.append(candidate)

	if filtered.is_empty():
		return move_candidates[_rng.randi_range(0, move_candidates.size() - 1)]
	return filtered[_rng.randi_range(0, filtered.size() - 1)]


func _is_box_away_pushable(box_cell: Vector2i) -> bool:
	return not _collect_away_goal_push_options(box_cell).is_empty()


func _pick_pusher_reposition_target(
	source_cell: Vector2i,
	move_candidates: Array[Vector2i],
	box_cell: Vector2i
) -> Vector2i:
	if move_candidates.is_empty():
		return source_cell

	var best_target: Vector2i = move_candidates[0]
	var best_score: int = -999999
	for candidate in move_candidates:
		var score: int = 0
		var distance_to_box: int = _enemy_distance_between(candidate, box_cell)
		if distance_to_box == 1:
			score += 240
		elif distance_to_box == 2:
			score += 180
		else:
			score += maxi(0, 120 - distance_to_box * 20)

		var future_push: Dictionary = _build_pusher_push_intent_plan(candidate, [], box_cell)
		if bool(future_push.get("enabled", false)):
			score += 300

		if score > best_score:
			best_score = score
			best_target = candidate

	return best_target


func _build_pusher_push_intent_plan(
	source_cell: Vector2i,
	move_candidates: Array[Vector2i],
	box_cell: Vector2i
) -> Dictionary:
	var options: Array[Dictionary] = _collect_away_goal_push_options(box_cell)
	if options.is_empty():
		return {"enabled": false}

	var best_plan: Dictionary = {}
	var best_score: int = -999999

	for option in options:
		var dir: Vector2i = Vector2i(option.get("dir", Vector2i.ZERO))
		var required_cell: Vector2i = Vector2i(option.get("required_cell", source_cell))
		var target_cell: Vector2i = Vector2i(option.get("target_cell", box_cell))
		var gain: int = int(option.get("gain", 0))

		if not _board_occupancy_service.is_walkable_for_box(_level, _walls, _boxes, _enemies, _player_pos, target_cell):
			continue
		if _enemy_index_at(target_cell) != -1:
			continue

		var ready_now: bool = source_cell == required_cell
		var can_step_to_ready: bool = _contains_cell(move_candidates, required_cell)
		if not ready_now and not can_step_to_ready:
			continue

		var score: int = gain * 100
		if ready_now:
			score += 1000
		elif can_step_to_ready:
			score += 500
		score -= _enemy_distance_between(source_cell, required_cell) * 10

		if score > best_score:
			best_score = score
			best_plan = {
				"enabled": true,
				"source_cell": box_cell,
				"dir": dir,
				"to": (source_cell if ready_now else required_cell),
			}

	if best_plan.is_empty():
		return {"enabled": false}
	return best_plan


func _collect_away_goal_push_options(box_cell: Vector2i) -> Array[Dictionary]:
	var dirs_4: Array[Vector2i] = [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.LEFT,
	]
	var options: Array[Dictionary] = []
	var base_goal_dist: int = _distance_to_nearest_goal(box_cell)
	var allow_any_dir: bool = _goals.is_empty()

	for dir in dirs_4:
		var target_cell: Vector2i = box_cell + dir
		if not _in_bounds(target_cell):
			continue

		var gain: int = 1 if allow_any_dir else (_distance_to_nearest_goal(target_cell) - base_goal_dist)
		if gain <= 0:
			continue

		options.append({
			"dir": dir,
			"target_cell": target_cell,
			"required_cell": box_cell - dir,
			"gain": gain,
		})

	return options


func _distance_to_nearest_goal(cell: Vector2i) -> int:
	if _goals.is_empty():
		return 0

	var best: int = _enemy_distance_between(cell, _goals[0])
	for i in range(1, _goals.size()):
		best = mini(best, _enemy_distance_between(cell, _goals[i]))
	return best


func _pick_random_cross_attack_target(attacker_cell: Vector2i) -> Vector2i:
	var dirs_4: Array[Vector2i] = [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.LEFT,
	]
	var candidates: Array[Vector2i] = []
	for dir in dirs_4:
		var target: Vector2i = attacker_cell + dir
		if _in_bounds(target):
			candidates.append(target)

	if candidates.is_empty():
		return attacker_cell
	return candidates[_rng.randi_range(0, candidates.size() - 1)]


func _consume_enemy_attack_stagger(enemy_idx: int) -> bool:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return false
	var state: Dictionary = _enemy_states[enemy_idx]
	var turns_left: int = int(state.get("attack_stagger_turns", 0))
	if turns_left <= 0:
		return false

	state["attack_stagger_turns"] = maxi(0, turns_left - 1)
	state["attack_intent"] = false
	_enemy_states[enemy_idx] = state
	return true


func _set_enemy_attack_intent(enemy_idx: int, enabled: bool) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return
	var state: Dictionary = _enemy_states[enemy_idx]
	state["attack_intent"] = enabled
	_enemy_states[enemy_idx] = state


func _set_enemy_push_intent(enemy_idx: int, enabled: bool) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return
	var state: Dictionary = _enemy_states[enemy_idx]
	state["push_intent"] = enabled
	_enemy_states[enemy_idx] = state


func _set_enemy_attack_stagger(enemy_idx: int, turns: int) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return
	var state: Dictionary = _enemy_states[enemy_idx]
	state["attack_intent"] = false
	state["attack_stagger_turns"] = maxi(0, turns)
	_enemy_states[enemy_idx] = state


func _fallback_enemy_move_decision(source_cell: Vector2i, move_candidates: Array[Vector2i]) -> Dictionary:
	if move_candidates.is_empty():
		return {
			"mode": "hold",
			"target": source_cell,
		}

	var roll: float = _rng.randf()
	var mode: String = "approach"
	if roll >= 0.60 and roll < 0.80:
		mode = "retreat"
	elif roll >= 0.80:
		mode = "wander"

	if mode == "wander":
		return {
			"mode": mode,
			"target": move_candidates[_rng.randi_range(0, move_candidates.size() - 1)],
		}

	var desired_distance: int = _enemy_distance_to_player(move_candidates[0])
	for candidate in move_candidates:
		var dist: int = _enemy_distance_to_player(candidate)
		if mode == "approach":
			desired_distance = mini(desired_distance, dist)
		else:
			desired_distance = maxi(desired_distance, dist)

	var filtered: Array[Vector2i] = []
	for candidate in move_candidates:
		if _enemy_distance_to_player(candidate) == desired_distance:
			filtered.append(candidate)

	if filtered.is_empty():
		filtered = move_candidates
	return {
		"mode": mode,
		"target": filtered[_rng.randi_range(0, filtered.size() - 1)],
	}


func _enemy_distance_to_player(cell: Vector2i) -> int:
	return _enemy_distance_between(cell, _player_pos)


func _enemy_type_at(enemy_idx: int) -> String:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return "melee"
	return _normalize_enemy_type(String(_enemy_states[enemy_idx].get("enemy_type", "melee")))


func _enemy_distance_between(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func _enemy_predict_damage(enemy_idx: int) -> int:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return 1
	var state: Dictionary = _enemy_states[enemy_idx]
	var base_damage: int = int(state.get("base_damage", 1))
	return max(1, base_damage)


func _consume_enemy_retreat_boost(enemy_idx: int) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return
	var state: Dictionary = _enemy_states[enemy_idx]
	if float(state.get("retreat_weight_boost_next", 0.0)) <= 0.0:
		return
	state["retreat_weight_boost_next"] = 0.0
	_enemy_states[enemy_idx] = state


func _mark_enemy_retreat_boost_if_adjacent(enemy_idx: int) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size() or enemy_idx >= _enemies.size():
		return
	if _enemy_distance_to_player(_enemies[enemy_idx]) > 1:
		return
	var state: Dictionary = _enemy_states[enemy_idx]
	var current_boost: float = float(state.get("retreat_weight_boost_next", 0.0))
	state["retreat_weight_boost_next"] = maxf(current_boost, 0.35)
	_enemy_states[enemy_idx] = state


func _show_enemy_attack_preview(from_cell: Vector2i, target_cell: Vector2i, damage: int) -> void:
	_enemy_attack_preview_entries = [{
		"from_cell": from_cell,
		"target_cell": target_cell,
		"damage": damage,
	}]
	queue_redraw()
	await _wait_action_gap(ENEMY_ATTACK_PREVIEW_GAP)
	_enemy_attack_preview_entries.clear()
	queue_redraw()


func _execute_enemy_attack(enemy_idx: int, target_cell: Vector2i, damage: int) -> Dictionary:
	var hit: bool = target_cell == _player_pos
	if hit:
		_apply_player_damage(damage)
		_spawn_action_fx("attack_slash", FX_ATTACK_DURATION, {"cell": target_cell})
		_spawn_attack_ring_fx(target_cell)
	else:
		_spawn_action_fx("attack_push_mark", FX_RING_DURATION, {"cell": target_cell})

	if enemy_idx < _enemy_states.size():
		var state: Dictionary = _enemy_states[enemy_idx]
		state["consecutive_hit_streak"] = 0
		if hit:
			state["last_hit_turn"] = _turn
		_enemy_states[enemy_idx] = state

	return {
		"hit": hit,
		"damage": damage if hit else 0,
	}


# 敌人推箱执行：语义与玩家推箱一致，仅推动相邻箱子一格且不能把箱子推到玩家/敌人/墙上。
func _execute_enemy_push(source_cell: Vector2i, dir: Vector2i) -> Dictionary:
	if dir == Vector2i.ZERO:
		return {"success": false}

	var box_idx: int = _box_index_at(source_cell)
	if box_idx == -1:
		return {"success": false}

	var target_cell: Vector2i = source_cell + dir
	if not _board_occupancy_service.is_walkable_for_box(_level, _walls, _boxes, _enemies, _player_pos, target_cell):
		return {"success": false}
	if _enemy_index_at(target_cell) != -1:
		return {"success": false}

	_spawn_bash_push_trail_fx(source_cell, target_cell, dir)
	_start_push_animation(box_idx, source_cell, target_cell)
	while bool(_push_anim.get("active", false)):
		await get_tree().process_frame

	return {
		"success": true,
		"from": source_cell,
		"to": target_cell,
	}


func _mark_enemy_attack_miss(enemy_idx: int) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_states.size():
		return
	var state: Dictionary = _enemy_states[enemy_idx]
	state["consecutive_hit_streak"] = 0
	_enemy_states[enemy_idx] = state


func _apply_player_damage(damage: int) -> int:
	if damage <= 0:
		return 0
	_play_hit_sfx()
	_player_hp = maxi(0, _player_hp - damage)
	_spawn_action_fx("enemy_hit", FX_HIT_DURATION, {"cell": _player_pos})
	if _player_hp <= 0:
		_level_failed = true
		_level_completed = false
		_status_message = _loc("你被敌人击倒。按 R 重试。", "You were defeated by enemies. Press R to retry.")
	return damage


# 敌人位移动画：用 Tween 进行格心到格心插值，避免瞬移观感。
func _animate_enemy_move_step(enemy_idx: int, from_cell: Vector2i, to_cell: Vector2i) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemies.size():
		return

	var enemy_node: Node2D = null
	if enemy_idx < _enemy_nodes.size():
		enemy_node = _enemy_nodes[enemy_idx]

	if not is_instance_valid(enemy_node):
		_enemies[enemy_idx] = to_cell
		if enemy_idx < _enemy_states.size():
			_enemy_states[enemy_idx]["cell"] = to_cell
		return

	_enemy_move_sync_paused = true
	enemy_node.position = _grid_to_world_center(from_cell)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(enemy_node, "position", _grid_to_world_center(to_cell), ENEMY_MOVE_DURATION)
	await tween.finished

	_enemies[enemy_idx] = to_cell
	if enemy_idx < _enemy_states.size():
		_enemy_states[enemy_idx]["cell"] = to_cell
	_enemy_move_sync_paused = false
	_sync_enemy_nodes_from_runtime_state()
	queue_redraw()

func _process_pulse_tiles() -> void:
	var result: Dictionary = _turn_resolution_service.process_pulse_tiles(
		_pulse_tiles,
		_is_pulse_active(_turn),
		_player_pos,
		_boxes
	)
	if not bool(result.get("failed", false)):
		return
	_level_failed = true
	_status_message = String(result.get("status_message", ""))


func _check_win_condition() -> void:
	_level_completed = _turn_resolution_service.check_win_condition(
		_goals,
		_boxes,
		_enemies,
		String(_level.get("objective_mode", "box")),
		_initial_enemy_count
	)


func _go_next_level_or_restart() -> void:
	var plan: Dictionary = _turn_resolution_service.get_next_level_plan(_level_index, _levels.size())
	_setup_level(int(plan.get("next_index", 0)))
	var message: String = String(plan.get("status_message", ""))
	if message != "":
		_status_message = message
		_update_ui()


func _open_main_menu(can_resume_to_previous_level: bool = false) -> void:
	_in_main_menu = true
	_can_resume_from_menu = can_resume_to_previous_level
	_objective_overlay_active = false
	_objective_overlay_context = ""
	_is_replaying_objective_tips = false
	_replay_objective_queue.clear()
	_set_push_button_highlight(false)
	_hud.hide_level_complete_overlay()
	_hud.hide_level_objective_overlay()
	_hud.set_main_menu_resume_hint(_can_resume_from_menu)
	_hud.show_main_menu(true)
	_queue_panel.visible = false
	_enemy_layer.visible = false
	queue_redraw()


func _close_main_menu_and_resume() -> void:
	if not _can_resume_from_menu:
		return

	_in_main_menu = false
	_can_resume_from_menu = false
	_hud.show_main_menu(false)
	_queue_panel.visible = true
	_enemy_layer.visible = true
	if _phase == Phase.LEVEL_END and _level_completed:
		var has_next_level: bool = _level_index < _levels.size() - 1
		_hud.show_level_complete_overlay(
			_current_level_display_name(),
			has_next_level,
			_level_complete_note_for_current_level()
		)
	else:
		_hud.hide_level_complete_overlay()
	_update_ui()
	queue_redraw()


func _on_menu_level_selected(level_index: int) -> void:
	_setup_level(level_index)


func _on_level_complete_next_requested() -> void:
	if _phase != Phase.LEVEL_END or not _level_completed:
		return
	_go_next_level_or_restart()


func _on_level_complete_menu_requested() -> void:
	_open_main_menu(false)


func _on_level_objective_confirmed() -> void:
	var context: String = _objective_overlay_context
	_objective_overlay_context = ""
	_objective_overlay_active = false
	if _is_replaying_objective_tips:
		_set_push_button_highlight(false)
		_show_next_replay_objective_tip()
		return
	if context == "level1_push_click":
		_level1_waiting_push_click = true
		_set_push_button_highlight(true)
		_status_message = _loc("请点击右上角推箱图标发送信号，然后移动进入下一回合。", "Click the Push icon at the top-right to send a signal, then move to the next turn.")
	elif context == "level1_delay":
		_status_message = _loc("你已了解信号延时规则，继续尝试推箱节奏。", "You now understand signal delay. Keep practicing push timing.")
	elif _status_message == _loc("请先确认本关目标。", "Please confirm this level's objective first."):
		if _level_index == 0:
			_status_message = _loc("先向右移动一步，进入下一个引导。", "Move one step right to proceed to the next guide.")
		else:
			_status_message = _loc("先移动一格开始回合。", "Move one tile first to start the turn.")
	_update_ui()
	queue_redraw()


func _on_hint_history_requested() -> void:
	if _in_main_menu or _level.is_empty():
		return
	if _objective_overlay_active:
		return
	if _shown_objective_tips.is_empty():
		_status_message = _loc("本关还没有可回看的提示。", "No replayable hints yet in this level.")
		_update_ui()
		queue_redraw()
		return

	_is_replaying_objective_tips = true
	_replay_objective_queue.clear()
	for item in _shown_objective_tips:
		_replay_objective_queue.append(item.duplicate(true))
	_show_next_replay_objective_tip()


func _show_next_replay_objective_tip() -> void:
	if _replay_objective_queue.is_empty():
		_is_replaying_objective_tips = false
		_status_message = _loc("提示回看结束。", "Hint replay finished.")
		_update_ui()
		queue_redraw()
		return

	var item: Dictionary = _replay_objective_queue.pop_front()
	var original_context: String = String(item.get("context", ""))
	var text: String = String(item.get("text", "")).strip_edges()
	if text == "":
		_show_next_replay_objective_tip()
		return
	var should_highlight_push: bool = original_context == "level1_push_click"
	_show_objective_overlay("replay", text, false, should_highlight_push)


func _current_level_display_name() -> String:
	var level_name: String = String(_level.get("name", "")).strip_edges()
	if level_name != "":
		return level_name
	return "Level%d" % [_level_index + 1]


func _level_complete_note_for_current_level() -> String:
	if _level_index == 0:
		return _loc("把箱子搬到绿色目标格上，也可以通关。", "You can also clear by moving boxes onto green goal tiles.")
	if _level_index == 1:
		return _loc("清空所有敌人也可以通关。", "You can also clear by defeating all enemies.")
	return _loc("后续关卡可任选通关方式：推箱到绿目标，或消灭全部敌人。", "In later levels, clear either by pushing boxes to green goals or defeating all enemies.")


func _level_start_objective_message(level_index: int) -> String:
	if level_index == 0:
		return _loc(
			"白色球是你，黄色是箱子，绿色是目标格。\n先用 WASD 移动，第一步先向右走，准备下达第一条推箱信号。",
			"The white orb is you, yellow are boxes, green are goal tiles.\nMove with WASD. First step: move right to prepare your first Push signal."
		)
	if level_index == 1:
		return _loc(
			"本关目标：击败全部敌人。\n回合流程：所有行动都会在你先移动后才执行；敌人会在你执行完指令后再行动。\n敌人提示：红色敌人会移动并攻击。\n地形提示：灰色区域是墙，玩家和箱子都不能穿过。\n信号颜色：红色是攻击，蓝色是击退。",
			"Objective: defeat all enemies.\nTurn flow: all actions execute only after you move first; enemies act after your commands resolve.\nEnemy hint: red enemies move and attack.\nTerrain hint: gray tiles are walls; neither you nor boxes can pass through.\nSignal colors: red is Attack, blue is Bash."
		)
	if level_index == 2:
		return _loc(
			"技能提示：A/B/P 分别代表攻击（红色）/击退（蓝色）/推箱（黄色）。\n通道规则：正常通道下，每回合每种信号只能发送 1 次。\n敌人提示：黄色敌人会移动并推箱，注意它与箱子的相对站位。\n同回合下达 B+P 会触发强力推箱连段；任意两种技能两两组合，都能形成组合技。",
			"Skill hint: A/B/P mean Attack (red) / Bash (blue) / Push (yellow).\nLane rule: in Normal Lane, each signal type can be sent once per turn.\nEnemy hint: yellow enemies move and push boxes; watch their relative position to boxes.\nSending B+P in the same turn triggers a strong push combo; any two skills can form combos."
		)
	if level_index == 3:
		return _loc(
			"技能提示：A（红）是攻击，P（黄）是推箱。\nA+P 的核心是把箱子挪到以自身为中心的十字区域内，所以特别适合把角落里的箱子腾挪出来。",
			"Skill hint: A (red) is Attack, P (yellow) is Push.\nA+P moves a box into your cross area, which is great for pulling boxes out of corners."
		)
	if level_index == 4:
		return _loc(
			"技能提示（关键概念）：A/B/P 对应攻击（红）/击退（蓝）/推箱（黄）。\nP+P 的关键效果是穿墙：触发后可以让推箱跨过墙体继续推进。学会利用 2->1 边界跨越来安排它，会更容易做出关键解法。",
			"Skill hint (key concept): A/B/P are Attack (red) / Bash (blue) / Push (yellow).\nP+P can pass through walls: once triggered, the box can continue advancing across a wall tile. Mastering 2->1 boundary crossing helps solve key setups."
		)
	return ""


func _compute_delay(source_cell: Vector2i) -> int:
	return DelayRuleServiceScript.compute_delay(_level, source_cell)


func _in_bounds(cell: Vector2i) -> bool:
	return BoardQueryServiceScript.in_bounds(_level, cell)


func _is_pulse_active(turn_value: int) -> bool:
	return BoardQueryServiceScript.is_pulse_active(_level, turn_value)


func _box_index_at(cell: Vector2i) -> int:
	return _board_occupancy_service.box_index_at(_boxes, cell)


func _contains_cell(cells: Array[Vector2i], target: Vector2i) -> bool:
	return BoardQueryServiceScript.contains_cell(cells, target)


func _copy_cells(source: Array) -> Array[Vector2i]:
	return BoardQueryServiceScript.copy_cells(source)


# 从关卡配置读取敌人出生数据，并构建运行时数组与场景实例。
func _load_enemy_runtime_from_level() -> void:
	_enemies.clear()
	_enemy_hps.clear()
	_enemy_states.clear()
	_next_enemy_id = 1

	var spawn_entries: Array[Dictionary] = _extract_enemy_spawns_from_level()
	for spawn in spawn_entries:
		var cell: Vector2i = Vector2i(spawn.get("cell", Vector2i.ZERO))
		if not _in_bounds(cell):
			continue
		if _is_enemy_spawn_blocked(cell):
			continue

		var enemy_type: String = String(spawn.get("type", "melee"))
		var runtime_state: Dictionary = _build_enemy_runtime_state(enemy_type, spawn)
		_enemies.append(cell)
		_enemy_hps.append(int(runtime_state.get("hp", ENEMY_MAX_HP)))
		_enemy_states.append(runtime_state)

	_rebuild_enemy_nodes()


# 兼容读取新旧关卡字段：优先 enemy_spawns，缺失时回退到 enemies。
func _extract_enemy_spawns_from_level() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw_spawns: Array = _level.get("enemy_spawns", [])
	for raw_spawn in raw_spawns:
		if not (raw_spawn is Dictionary):
			continue
		var spawn: Dictionary = raw_spawn
		var enemy_type: String = _normalize_enemy_type(String(spawn.get("type", "melee")))
		result.append({
			"cell": Vector2i(spawn.get("cell", Vector2i.ZERO)),
			"type": enemy_type,
			"hp": int(spawn.get("hp", _enemy_max_hp_by_type(enemy_type))),
		})

	if not result.is_empty():
		return result

	var legacy_cells: Array = _level.get("enemies", [])
	for raw_cell in legacy_cells:
		result.append({
			"cell": Vector2i(raw_cell),
			"type": "melee",
			"hp": ENEMY_MAX_HP,
		})
	return result


# 构建敌人运行时状态：本阶段仅建立数据结构，不启用行为执行。
func _build_enemy_runtime_state(enemy_type: String, spawn: Dictionary) -> Dictionary:
	var normalized_type: String = _normalize_enemy_type(enemy_type)
	var max_hp_value: int = _enemy_max_hp_by_type(normalized_type)
	var hp_input: int = int(spawn.get("hp", max_hp_value))
	var hp_value: int = clampi(hp_input, 1, max_hp_value)
	return {
		"enemy_id": _alloc_enemy_id(),
		"enemy_type": normalized_type,
		"hp": hp_value,
		"max_hp": max_hp_value,
		"base_damage": _enemy_base_damage_by_type(normalized_type),
		"consecutive_hit_streak": 0,
		"streak_bonus_step": _enemy_streak_step_by_type(normalized_type),
		"last_hit_turn": -1,
		"retreat_weight_boost_next": 0.0,
		"attack_intent": false,
		"push_intent": false,
		"attack_stagger_turns": 0,
	}


func _normalize_enemy_type(enemy_type: String) -> String:
	var normalized: String = enemy_type.strip_edges().to_lower()
	if normalized == "melee" or normalized == "pusher":
		return normalized
	return "melee"


func _enemy_scene_for_type(enemy_type: String) -> PackedScene:
	match _normalize_enemy_type(enemy_type):
		"melee":
			return EnemyMeleeScene
		"pusher":
			return EnemyPusherScene
		_:
			return EnemyMeleeScene


func _enemy_max_hp_by_type(enemy_type: String) -> int:
	match _normalize_enemy_type(enemy_type):
		"melee":
			return 5
		"pusher":
			return 2
		_:
			return ENEMY_MAX_HP


func _enemy_base_damage_by_type(enemy_type: String) -> int:
	match _normalize_enemy_type(enemy_type):
		"melee":
			return 1
		"pusher":
			return 0
		_:
			return 1


func _enemy_streak_step_by_type(enemy_type: String) -> int:
	match _normalize_enemy_type(enemy_type):
		"melee":
			return 1
		"pusher":
			return 0
		_:
			return 1


func _alloc_enemy_id() -> int:
	var enemy_id: int = _next_enemy_id
	_next_enemy_id += 1
	return enemy_id


func _is_enemy_spawn_blocked(cell: Vector2i) -> bool:
	if _contains_cell(_walls, cell):
		return true
	if _contains_cell(_boxes, cell):
		return true
	if cell == _player_pos:
		return true
	if _contains_cell(_enemies, cell):
		return true
	return false


# 根据运行时状态重建敌人节点，便于在远程树与场景中可视调试。
func _rebuild_enemy_nodes() -> void:
	_clear_enemy_nodes()
	if _enemy_layer == null:
		return

	for state in _enemy_states:
		var enemy_type: String = String(state.get("enemy_type", "melee"))
		var enemy_scene: PackedScene = _enemy_scene_for_type(enemy_type)
		var enemy_node: Node2D = enemy_scene.instantiate() as Node2D
		if enemy_node == null:
			continue

		var enemy_id: int = int(state.get("enemy_id", _enemy_nodes.size() + 1))
		enemy_node.name = _enemy_node_name(enemy_type, enemy_id)
		enemy_node.add_to_group("enemies")
		_enemy_layer.add_child(enemy_node)
		_enemy_nodes.append(enemy_node)
		if enemy_node.has_method("setup_from_runtime_state"):
			enemy_node.call("setup_from_runtime_state", state)


func _clear_enemy_nodes() -> void:
	_enemy_nodes.clear()
	if _enemy_layer == null:
		return
	for child in _enemy_layer.get_children():
		_enemy_layer.remove_child(child)
		child.queue_free()


# 将数组状态同步到敌人节点，保证坐标、HP、连击状态可在场景树中追踪。
func _sync_enemy_nodes_from_runtime_state() -> void:
	if _enemy_layer == null:
		return
	if _enemy_nodes.size() != _enemies.size():
		_rebuild_enemy_nodes()

	var count: int = mini(_enemy_nodes.size(), _enemies.size())
	for i in range(count):
		var enemy_node: Node2D = _enemy_nodes[i]
		if enemy_node == null:
			continue

		enemy_node.position = _grid_to_world_center(_enemies[i])
		if enemy_node.has_method("apply_visual_scale_by_tile"):
			enemy_node.call("apply_visual_scale_by_tile", _tile_size)
		if i < _enemy_states.size():
			var state: Dictionary = _enemy_states[i]
			state["cell"] = _enemies[i]
			if i < _enemy_hps.size():
				state["hp"] = _enemy_hps[i]
			_enemy_states[i] = state
			if enemy_node.has_method("update_runtime_state"):
				enemy_node.call("update_runtime_state", state)


func _grid_to_world_center(cell: Vector2i) -> Vector2:
	return _grid_offset + Vector2((float(cell.x) + 0.5) * _tile_size, (float(cell.y) + 0.5) * _tile_size)


func _remove_enemy_runtime_at(enemy_idx: int) -> void:
	if enemy_idx < 0:
		return
	if enemy_idx < _enemies.size():
		_enemies.remove_at(enemy_idx)
	if enemy_idx < _enemy_hps.size():
		_enemy_hps.remove_at(enemy_idx)
	if enemy_idx < _enemy_states.size():
		_enemy_states.remove_at(enemy_idx)
	_remove_enemy_node_at_index(enemy_idx)


func _remove_enemy_node_at_index(enemy_idx: int) -> void:
	if enemy_idx < 0 or enemy_idx >= _enemy_nodes.size():
		return
	var enemy_node: Node2D = _enemy_nodes[enemy_idx]
	_enemy_nodes.remove_at(enemy_idx)
	if is_instance_valid(enemy_node):
		enemy_node.queue_free()


func _enemy_node_name(enemy_type: String, enemy_id: int) -> String:
	var type_tag: String = _normalize_enemy_type(enemy_type).capitalize()
	return "Enemy_%s_%02d" % [type_tag, enemy_id]


func _keycode_to_dir(keycode: int) -> Vector2i:
	return InputMappingServiceScript.keycode_to_dir(keycode)


func _start_push_animation(box_index: int, from_cell: Vector2i, to_cell: Vector2i, sfx_kind: String = "push") -> void:
	if sfx_kind == "pp":
		_play_push_pp_sfx()
	else:
		_play_push_sfx()
	_push_anim = _push_animation_service.start_push_animation(box_index, from_cell, to_cell)
	queue_redraw()


func _start_push_animation_pp(box_index: int, from_cell: Vector2i, to_cell: Vector2i) -> void:
	_start_push_animation(box_index, from_cell, to_cell, "pp")


func _update_push_animation(delta: float) -> void:
	_push_anim = _push_animation_service.update_push_animation(
		_push_anim,
		_boxes,
		delta,
		PUSH_ANIM_PRE_DELAY,
		PUSH_ANIM_MOVE_DURATION
	)
	queue_redraw()


# 结算内动作节奏控制：用于动作与动作之间、或组合技子步骤之间留出可读间隔。
func _wait_action_gap(duration: float) -> void:
	if duration <= 0.0:
		return
	await get_tree().create_timer(duration).timeout


# 间隔判定只针对“战场可见动作”；纯队列维护动作不插入停顿，避免拖慢节奏。
func _should_wait_between_entries(current_entry: Dictionary, next_entry: Dictionary) -> bool:
	var current_type: String = String(current_entry.get("type", ""))
	var next_type: String = String(next_entry.get("type", ""))
	if current_type == "delete_oldest" or next_type == "delete_oldest":
		return false
	return true


# 更新行动特效寿命。特效存在期间每帧重绘。
func _update_action_fx(delta: float) -> void:
	if _action_fx_service.update_effects(_action_fx, delta):
		queue_redraw()


# 通用特效注册入口。
func _spawn_action_fx(kind: String, duration: float, payload: Dictionary = {}) -> void:
	_action_fx_service.append_effect(_action_fx, kind, duration, payload)
	queue_redraw()


func _spawn_attack_slash_fx(cell: Vector2i) -> void:
	_spawn_action_fx("attack_slash", FX_ATTACK_DURATION, {"cell": cell})


func _spawn_bash_strike_fx(cell: Vector2i, dir: Vector2i, success: bool) -> void:
	_spawn_action_fx("bash_strike", FX_BASH_DURATION, {
		"cell": cell,
		"dir": dir,
		"success": success,
	})


func _spawn_enemy_hit_fx(cell: Vector2i) -> void:
	_spawn_action_fx("enemy_hit", FX_HIT_DURATION, {"cell": cell})


func _spawn_attack_ring_fx(cell: Vector2i) -> void:
	_spawn_action_fx("attack_ring", FX_RING_DURATION, {"cell": cell})


func _spawn_bash_ring_fx(cell: Vector2i) -> void:
	_spawn_action_fx("bash_ring", FX_RING_DURATION, {"cell": cell})


func _spawn_attack_push_mark_fx(cell: Vector2i) -> void:
	_spawn_action_fx("attack_push_mark", FX_RING_DURATION, {"cell": cell})


func _spawn_bash_push_trail_fx(from_cell: Vector2i, to_cell: Vector2i, dir: Vector2i) -> void:
	_spawn_action_fx("bash_push_trail", FX_PUSH_TRAIL_DURATION, {
		"from_cell": from_cell,
		"to_cell": to_cell,
		"dir": dir,
	})


# 绘制行动特效（攻击/击退/组合技）。
func _draw_action_fx() -> void:
	_action_fx_service.draw_effects(self, _action_fx, _tile_size, _grid_offset)


# 绘制敌人意图：近战显示红色攻击范围；推箱敌人显示黄色推箱标识。
func _draw_enemy_attack_intent_overlay() -> void:
	var dirs_4: Array[Vector2i] = [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.LEFT,
	]
	var count: int = mini(_enemies.size(), _enemy_states.size())
	for i in range(count):
		var state: Dictionary = _enemy_states[i]
		var attack_intent: bool = bool(state.get("attack_intent", false))
		var push_intent: bool = bool(state.get("push_intent", false))
		if not attack_intent and not push_intent:
			continue

		var origin_cell: Vector2i = _enemies[i]
		var origin_center: Vector2 = _grid_to_world_center(origin_cell)

		if push_intent and not attack_intent:
			var push_icon_center: Vector2 = origin_center + Vector2(0.0, -_tile_size * 0.46)
			var push_icon_radius: float = _tile_size * 0.14
			draw_circle(push_icon_center, push_icon_radius, Color(0.98, 0.86, 0.22, 0.95))
			draw_circle(push_icon_center, push_icon_radius, Color(1.00, 0.98, 0.78, 0.96), false, 2.0)
			var marker_half: float = push_icon_radius * 0.56
			var marker_rect: Rect2 = Rect2(
				push_icon_center - Vector2(marker_half, marker_half),
				Vector2(marker_half * 2.0, marker_half * 2.0)
			)
			draw_rect(marker_rect, Color(0.56, 0.42, 0.02, 0.96), true)
			draw_rect(marker_rect, Color(1.00, 0.98, 0.82, 0.92), false, 1.6)
			continue

		for dir in dirs_4:
			var target_cell: Vector2i = origin_cell + dir
			if not _in_bounds(target_cell):
				continue
			var center: Vector2 = _grid_to_world_center(target_cell)
			var half: float = _tile_size * 0.5
			var rect: Rect2 = Rect2(center - Vector2(half, half), Vector2(_tile_size, _tile_size))
			draw_rect(rect, Color(0.98, 0.24, 0.20, 0.18), true)
			draw_rect(rect, Color(1.00, 0.70, 0.64, 0.84), false, 2.0)
			draw_line(origin_center, center, Color(1.00, 0.70, 0.64, 0.52), 1.4)

		var icon_center: Vector2 = origin_center + Vector2(0.0, -_tile_size * 0.46)
		var icon_radius: float = _tile_size * 0.14
		draw_circle(icon_center, icon_radius, Color(0.96, 0.22, 0.18, 0.95))
		draw_circle(icon_center, icon_radius, Color(1.00, 0.82, 0.78, 0.92), false, 2.0)
		var line_w: float = maxf(1.6, _tile_size * 0.05)
		draw_line(
			icon_center + Vector2(0.0, -icon_radius * 0.45),
			icon_center + Vector2(0.0, icon_radius * 0.15),
			Color(1.00, 0.96, 0.92, 0.98),
			line_w
		)
		draw_circle(icon_center + Vector2(0.0, icon_radius * 0.46), icon_radius * 0.14, Color(1.00, 0.96, 0.92, 0.98))


# 绘制敌人攻击预警：目标格高亮 + 来源连线 + 伤害数字。
func _draw_enemy_attack_preview() -> void:
	var font: Font = ThemeDB.fallback_font
	for entry in _enemy_attack_preview_entries:
		var target_cell: Vector2i = Vector2i(entry.get("target_cell", Vector2i.ZERO))
		if not _in_bounds(target_cell):
			continue

		var from_cell: Vector2i = Vector2i(entry.get("from_cell", target_cell))
		var damage: int = int(entry.get("damage", 1))
		var center: Vector2 = _grid_to_world_center(target_cell)
		var half: float = _tile_size * 0.5
		var rect: Rect2 = Rect2(center - Vector2(half, half), Vector2(_tile_size, _tile_size))
		draw_rect(rect, Color(0.98, 0.36, 0.22, 0.32), true)
		draw_rect(rect, Color(1.00, 0.62, 0.46, 0.96), false, 4.0)
		draw_circle(center, _tile_size * 0.18, Color(1.00, 0.78, 0.56, 0.24))

		if _in_bounds(from_cell):
			var from_center: Vector2 = _grid_to_world_center(from_cell)
			draw_line(from_center, center, Color(1.00, 0.76, 0.58, 0.96), 3.2)

		if font != null:
			var text_pos: Vector2 = rect.position + Vector2(_tile_size * 0.12, _tile_size * 0.34)
			var text: String = _loc("伤害 %d", "DMG %d", [damage])
			draw_string(
				font,
				text_pos + Vector2(1.0, 1.0),
				text,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1.0,
				int(clampf(_tile_size * 0.20, 11.0, 17.0)),
				Color(0.15, 0.08, 0.06, 0.62)
			)
			draw_string(
				font,
				text_pos,
				text,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1.0,
				int(clampf(_tile_size * 0.20, 11.0, 17.0)),
				Color(1.00, 0.94, 0.86, 0.95)
			)


func _push_anim_progress() -> float:
	return _push_animation_service.push_anim_progress(
		_push_anim,
		PUSH_ANIM_PRE_DELAY,
		PUSH_ANIM_MOVE_DURATION
	)


func _update_ui() -> void:
	var snapshot: Array[Dictionary] = _queue.snapshot()
	var timeline_base_turn: int = _timeline_base_turn()
	var planning_mode: bool = _phase == Phase.COMMAND
	var combo_group_by_id: Dictionary = CommandMergeServiceScript.predict_combo_group_map(snapshot, _turn)

	var phase_name: String = UiTextServiceScript.phase_to_text(
		_phase,
		Phase.MOVE,
		Phase.COMMAND,
		Phase.RESOLVE,
		Phase.LEVEL_END
	)
	var turns_text: String = (str(_turns_left) if _has_turn_limit else "")

	_update_tutorial_hint(snapshot, planning_mode)

	_hud.update_compact(
		_turn,
		phase_name,
		_player_hp,
		PLAYER_MAX_HP,
		turns_text,
		_status_message
	)
	_hud.update_channel_mode(_quick_channel_mode_fast)
	_hud.update_hint(_tutorial_hint_text)
	_update_layout()
	var hide_attack_and_bash_ui: bool = _should_hide_attack_and_bash_ui()
	_attack_button.visible = not hide_attack_and_bash_ui
	_bash_button.visible = not hide_attack_and_bash_ui
	var command_phase_active: bool = _phase == Phase.COMMAND
	var per_turn_limit: int = _signal_send_limit_per_turn()
	_attack_button.disabled = not command_phase_active or not _is_signal_command_enabled_this_level("attack_a") or _signal_sent_count("attack_a") >= per_turn_limit
	_bash_button.disabled = not command_phase_active or not _is_signal_command_enabled_this_level("bash_b") or _signal_sent_count("bash_b") >= per_turn_limit
	_push_button.disabled = not command_phase_active or not _is_signal_command_enabled_this_level("push") or _signal_sent_count("push") >= per_turn_limit

	var lane_cells: int = 4
	var preview_eta: int = -1
	if planning_mode:
		preview_eta = int(maxi(0, _preview_command_delay() - 1))
	var timeline_entries: Array[Dictionary] = _queue_view_model_service.build_timeline_entries(
		snapshot,
		timeline_base_turn,
		combo_group_by_id
	)
	_queue_panel.update_timeline(timeline_entries, lane_cells, 0, preview_eta)

	var queue_text: String = _queue_view_model_service.build_queue_details_text(
		snapshot,
		timeline_base_turn,
		planning_mode
	)
	_queue_panel.update_queue(queue_text)
	_queue_panel.set_details_visible(_show_debug_queue_details)


func _timeline_base_turn() -> int:
	if _phase == Phase.COMMAND:
		return _turn + 1
	return _turn


# 根据当前通道模式预览“如果现在下令”将使用的延迟。
func _preview_command_delay() -> int:
	if _quick_channel_mode_fast:
		return 1
	return int(maxi(1, _compute_delay(_player_pos)))


func _signal_send_limit_per_turn() -> int:
	if _quick_channel_mode_fast:
		return 2
	return 1


func _signal_sent_count(action_type: String) -> int:
	return int(_signal_send_count_by_type.get(action_type, 0))


func _reset_signal_send_limits() -> void:
	_signal_send_count_by_type["attack_a"] = 0
	_signal_send_count_by_type["bash_b"] = 0
	_signal_send_count_by_type["push"] = 0


func _signal_action_name(action_type: String) -> String:
	match action_type:
		"attack_a":
			return _loc("攻击", "Attack")
		"bash_b":
			return _loc("击退", "Bash")
		"push":
			return _loc("推箱", "Push")
		_:
			return _loc("信号", "Signal")


func _is_signal_command_enabled_this_level(action_type: String) -> bool:
	if _level_index == 0:
		return action_type not in ["attack_a", "bash_b"]
	if _level_index == 1:
		return action_type != "push"
	return true


func _signal_disabled_message(action_type: String) -> String:
	if _level_index == 0 and action_type in ["attack_a", "bash_b"]:
		return _loc("第一关已禁用 A/B，请先专注推箱与时序。", "A/B are disabled in Level 1. Focus on push timing first.")
	if _level_index == 1 and action_type == "push":
		return _loc("第二关已禁用 P，请用 A 与 B 练习战斗与控位。", "P is disabled in Level 2. Practice combat and positioning with A/B.")
	return _loc("%s在本关暂不可用。", "%s is unavailable in this level.", [_signal_action_name(action_type)])


func _reset_level_tutorial_runtime_state() -> void:
	_scheduled_objective_context = ""
	_scheduled_objective_text = ""
	_scheduled_objective_show_at_ms = -1
	_level1_moved_once = false
	_level1_push_prompt_triggered = false
	_level1_waiting_push_click = false
	_level1_push_signal_sent = false
	_level1_delay_prompt_triggered = false
	_shown_objective_tips.clear()
	_replay_objective_queue.clear()
	_is_replaying_objective_tips = false
	_set_push_button_highlight(false)


func _show_objective_overlay(
	context: String,
	objective_text: String,
	record_history: bool = true,
	highlight_push: bool = false
) -> void:
	var trimmed: String = objective_text.strip_edges()
	if trimmed == "":
		return
	_objective_overlay_active = true
	_objective_overlay_context = context
	_set_push_button_highlight(highlight_push or context == "level1_push_click")
	_status_message = _loc("请先确认提示后继续操作。", "Please confirm the tip before continuing.")
	if record_history:
		_shown_objective_tips.append({
			"context": context,
			"text": trimmed,
		})
	_hud.show_level_objective_overlay(_current_level_display_name(), trimmed)
	_update_ui()
	queue_redraw()


func _schedule_objective_overlay(context: String, objective_text: String, delay_seconds: float = GUIDE_POPUP_BUFFER_SECONDS) -> void:
	_scheduled_objective_context = context
	_scheduled_objective_text = objective_text
	_scheduled_objective_show_at_ms = Time.get_ticks_msec() + int(maxf(0.0, delay_seconds) * 1000.0)


func _try_show_scheduled_objective_overlay() -> void:
	if _scheduled_objective_show_at_ms < 0:
		return
	if Time.get_ticks_msec() < _scheduled_objective_show_at_ms:
		return
	if _in_main_menu or _level.is_empty():
		return
	if _is_replaying_objective_tips:
		return
	if _objective_overlay_active:
		return

	var context: String = _scheduled_objective_context
	var text: String = _scheduled_objective_text
	_scheduled_objective_context = ""
	_scheduled_objective_text = ""
	_scheduled_objective_show_at_ms = -1
	if context == "level1_push_click" and _level1_push_signal_sent:
		return
	_show_objective_overlay(context, text)


func _schedule_level1_tutorial_overlays_after_resolve() -> void:
	if _level_index != 0:
		return
	if _level_failed or _level_completed:
		return

	if _level1_moved_once and not _level1_push_prompt_triggered and not _level1_push_signal_sent:
		_level1_push_prompt_triggered = true
		_schedule_objective_overlay(
			"level1_push_click",
			_loc(
				"做得好。下一步请点击右上角黄色【推箱】图标发送信号。\n发送后再移动一次，推箱会在下一回合自动执行。",
				"Good job. Next, click the yellow Push icon at the top-right to send a signal.\nMove once more and it will execute next turn."
			)
		)
		return

	var level1_delay_value: int = int(maxi(1, _compute_delay(_player_pos)))
	if level1_delay_value >= 2 and _level1_push_signal_sent and not _level1_delay_prompt_triggered:
		_level1_delay_prompt_triggered = true
		_schedule_objective_overlay(
			"level1_delay",
			_loc(
				"信号延时说明：蓝色格是信号源。\n关卡里地面上的 1/2/3 表示：你在该区域发送信号后，需要经过 1/2/3 次移动，小球才会执行。\n离信号源越远，信号到达越慢。",
				"Delay hint: blue tiles are signal sources.\nThe numbers 1/2/3 on the ground mean you need 1/2/3 moves after sending for the signal to execute.\nThe farther from the source, the slower it arrives."
			)
		)


func _set_push_button_highlight(active: bool) -> void:
	if _push_button == null:
		return
	if not _push_button.has_method("set_guide_highlight"):
		return
	_push_button.call("set_guide_highlight", active)


func _should_hide_attack_and_bash_ui() -> bool:
	return _level_index == 0 and not _in_main_menu


func _should_show_mode_panel() -> bool:
	return not (_level_index == 0 and not _in_main_menu)


func _should_show_combo_guide_panel() -> bool:
	if _in_main_menu or _level.is_empty():
		return false
	var level_order: int = int(_level.get("level_order", _level_index + 1))
	return level_order >= 6


func _update_tutorial_hint(snapshot: Array[Dictionary], planning_mode: bool) -> void:
	# 每个教学关卡给出对应机制提示。
	if _level_index == 1:
		_tutorial_hint_text = _loc("提示：本关禁用 P。多用 A 与 B 处理敌人站位，先打出稳定节奏。", "Hint: P is disabled here. Use A/B to control enemy positions and build stable rhythm.")
		return

	if _level_index == 2:
		_tutorial_hint_text = ""
		return

	if _level_index == 3:
		_tutorial_hint_text = ""
		return

	if _level_index == 4:
		_tutorial_hint_text = ""
		return

	if _level_index != 0:
		_tutorial_hint_text = ""
		return

	if _try_set_tutorial_hint(
		"intro_command",
		_phase == Phase.COMMAND and _turn == 1,
		_loc("提示：第一关禁用 A/B。先下达一条推箱指令，再移动进入下一回合触发。", "Hint: A/B are disabled in Level 1. Send one Push signal first, then move to trigger next turn.")
	):
		return

	if _try_set_tutorial_hint(
		"intro_track",
		planning_mode and not snapshot.is_empty(),
		_loc("提示：信号轨道最左侧是触发区，图标会随回合向左推进。", "Hint: the far-left cell is the trigger zone; icons move left each turn.")
	):
		return

	if _try_set_tutorial_hint(
		"intro_quick",
		planning_mode and not _quick_channel_mode_fast and _preview_command_delay() > 1,
		_loc("提示：按 Q 切换快速通道，发送的信号都会在下一回合执行。", "Hint: press Q to switch to Fast Lane; sent signals execute next turn.")
	):
		return


func _toggle_quick_channel_mode() -> void:
	_quick_channel_mode_fast = not _quick_channel_mode_fast
	if _quick_channel_mode_fast:
		_status_message = _loc("已切换为快速通道。发送的信号将在下一回合执行。", "Switched to Fast Lane. Sent signals will execute next turn.")
	else:
		_status_message = _loc("已切换为正常通道。发送延迟由信号距离决定。", "Switched to Normal Lane. Delay now depends on signal distance.")
	_update_ui()
	queue_redraw()


func _try_set_tutorial_hint(key: String, condition: bool, hint_text: String) -> bool:
	if not condition:
		return false
	if _tutorial_hints_seen.has(key):
		return false
	_tutorial_hints_seen[key] = true
	_tutorial_hint_text = hint_text
	return true


func _loc(zh_text: String, en_text: String, args: Array = []) -> String:
	return LocalizationServiceScript.pick(zh_text, en_text, args)
