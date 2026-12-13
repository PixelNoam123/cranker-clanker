extends Node

@onready var player_a: AudioStreamPlayer = $PlayerA
@onready var player_b: AudioStreamPlayer = $PlayerB

var active_player: AudioStreamPlayer
var active_tweens: Dictionary = {}

func _ready() -> void:
	active_player = player_a

func _ensure_players() -> void:
	if not player_a:
		player_a = get_node_or_null("PlayerA")
		if not player_a:
			player_a = AudioStreamPlayer.new()
			player_a.name = "PlayerA"
			player_a.bus = &"Master"
			add_child(player_a)

	if not player_b:
		player_b = get_node_or_null("PlayerB")
		if not player_b:
			player_b = AudioStreamPlayer.new()
			player_b.name = "PlayerB"
			player_b.bus = &"Master"
			add_child(player_b)

	if not active_player:
		active_player = player_a

func play_sound(new_stream: AudioStream, fade_duration: float = 1.0, volume: float = 0.5) -> void:
	if not new_stream:
		return

	_ensure_players()

	if active_player.stream == new_stream and active_player.playing:
		return

	var old_player: AudioStreamPlayer = active_player
	var next_player: AudioStreamPlayer = player_b if active_player == player_a else player_a
	active_player = next_player

	if old_player.playing:
		_fade_player(old_player, 0.0, fade_duration, true)

	next_player.stream = new_stream
	next_player.volume_db = linear_to_db(volume)
	next_player.play()
	_fade_player(next_player, 1.0, fade_duration, false)

func stop_sound(fade_duration: float = 1.0) -> void:
	_ensure_players()
	for player in [player_a, player_b]:
		if player.playing:
			_fade_player(player, 0.0, fade_duration, true)

func _fade_player(player: AudioStreamPlayer, target_linear: float, duration: float, stop_on_finish: bool) -> void:
	if active_tweens.has(player) and active_tweens[player].is_valid():
		active_tweens[player].kill()

	var start_linear: float = db_to_linear(player.volume_db)
	var tween: Tween = create_tween()
	active_tweens[player] = tween

	tween.tween_method(
		func(val: float) -> void: player.volume_db = linear_to_db(val),
		start_linear,
		target_linear,
		duration
	).set_trans(Tween.TRANS_SINE)

	if stop_on_finish:
		tween.tween_callback(player.stop)

func change_volume(value: float, bus_idx: int = 0) -> void:
	if bus_idx < 0 or bus_idx >= AudioServer.bus_count:
		return
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))
