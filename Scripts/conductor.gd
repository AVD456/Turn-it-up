extends Node

signal beat(n : int)
signal eight(n : int)
signal bar(n : int)
signal loop_finished(n : int)

var base_bpm : float = 100.0
var bpm : float = 100.0
var time_signature : int = 4

var latency_offset : float = 0.0

var song_beat : float = 0.0
var running : bool = false

var _player : AudioStreamPlayer
var _loop_length : float = 0.0
var _loop_beats : float = 64.0
var _sec_per_beat : float = 0.6
var _loops : int = 0
var _last_raw : float = 0.0
var _last_beat : int = -1
var _last_eighth : int = -1

func start(player : AudioStreamPlayer, file_bpm : float, time_sig : int = 4, start_beat : float = 0.0):
	_player = player
	base_bpm = file_bpm
	bpm = file_bpm
	time_signature = time_sig

	_sec_per_beat = 60.0 / file_bpm
	_loop_length = player.stream.get_length()
	_loop_beats = maxf(1.0, roundf(_loop_length / _sec_per_beat))

	var expected = _loop_beats * _sec_per_beat
	if absf(_loop_length - expected) > 0.01:
		push_warning("Loop is %.3fs but %d beats at %d BPM is %.3fs (off by %.0f ms). Fix the export."
			% [_loop_length, int(_loop_beats), int(file_bpm), expected, absf(_loop_length - expected) * 1000.0])

	_loops = floori(start_beat / _loop_beats)
	var start_raw = fposmod(start_beat, _loop_beats) * _sec_per_beat
	_last_raw = start_raw
	_last_beat = -1 if start_beat <= 0.0 else floori(start_beat)
	_last_eighth = -1 if start_beat <= 0.0 else floori(start_beat * 2.0)
	song_beat = start_beat

	player.play(start_raw)
	running = true

func stop():
	running = false

	if _player:
		_player.stop()

func _process(delta: float) -> void:
	if not running or _player == null or not _player.playing:
		return

	var raw = _player.get_playback_position()

	if raw < _last_raw - 0.1:
		_loops += 1
		loop_finished.emit(_loops)
	_last_raw = raw

	var pos = raw + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency() + latency_offset
	pos = clampf(pos, 0.0, _loop_beats * _sec_per_beat)

	var new_beat = _loops * _loop_beats + pos / _sec_per_beat
	song_beat = maxf(song_beat, new_beat)
	fire_signals()

func fire_signals():
	var current_beat = floori(song_beat)

	while _last_beat < current_beat:
		_last_beat += 1
		beat.emit(_last_beat)
		if _last_beat % time_signature == 0:
			@warning_ignore("integer_division")
			bar.emit(_last_beat / time_signature)

	var current_eighth = floori(song_beat * 2.0)

	while _last_eighth < current_eighth:
		_last_eighth += 1
		eight.emit(_last_eighth)

func beat_pulse() -> float:
	return 1.0 - fposmod(song_beat, 1.0)

func seconds_to_beats(sec : float) -> float:
	return sec / _sec_per_beat
