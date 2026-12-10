extends Node

const CROSSFADE_SEC : float = 1.0
const FINAL_CROSSFADE_SEC : float = 0.15 #for last room onyl 
const MIN_LINEAR : float = 0.0001
const EXT := "wav"

const ROOM_BPM : Array = [70, 75, 80, 85, 90, 95, 100, 105, 110, 115, 180]

var _players : Array[AudioStreamPlayer] = []
var current : int = -1
var tweens : Array = []

func _ready() -> void:
	for room in ROOM_BPM.size():
		var path = "res://music/room_%02d.%s" % [room + 1, EXT]
		var player = AudioStreamPlayer.new()
		if ResourceLoader.exists(path):
			player.stream = load(path)
		else:
			push_warning("Missing resource: " + path)
		
		player.bus = "Music"
		add_child(player)
		
		_players.append(player)
		tweens.append(null)
			
func build_track(tempo: int) -> AudioStreamPlayer:
	var sync = AudioStreamSynchronized.new()
	sync.stream_count = STEMS.size()
	for stem in STEMS.size():
		var path = "res://Music/%d_%s.ogg" % [TEMPOS[tempo], STEMS[stem]]
		if ResourceLoader.exists(path):
			sync.set_sync_stream(stem, load(path))
		else:
			push_warning("Missing resource: " + path)
	
	var player : AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = sync
	player.bus = "Music"
	add_child(player)
	
	return player
	
func set_room(room : int):
	room = clamp(room, 0, ROOM_TIER.size() - 1)
	wanted_tier = ROOM_TIER[room]
	speed_change = float(ROOM_BPM[room]) / float(TEMPOS[wanted_tier])
	wanted_layers = ROOM_LAYERS[room]
	apply_volume(room, current_tier == -1)
	
	if current_tier == -1:
		switch_to(wanted_tier)
		apply_mask(true)
	elif wanted_tier != current_tier:
		switch_to(wanted_tier)
		apply_mask(false)
	else:
		tween_speed()
	
		
func _on_bar(n : int) -> void:
	apply_mask(false)

func switch_to(tier : int):
	if speed_tween:
		speed_tween.kill()
	
	var old: AudioStreamPlayer = null
	var carry : float = 0.0
	
	if current_tier == -1:
		old = _players[current_tier]
		carry = Conductor.song_beat
	
	finish_fade()
	
	current_tier = tier
	
	var new_player = _players[tier]
	new_player.pitch_scale = speed_change
	push_volumes()
	Conductor.start(new_player, float(TEMPOS[tier]), 4, carry)
	
	if old != null:
		var secs = FINAL_CROSSFADE_SEC if tier == TEMPOS.size() -1 else CROSSFADE_SEC
		new_player.volume_db = SILENCE_DB
		fading_player = old
		fade_tween = create_tween().set_parallel(true)
		fade_tween = tween_property(new_player, "volume_dB", 0.0, secs)
		fade_tween = tween_property(old, "volume_dB", SILENCE_DB, secs)
		
	
