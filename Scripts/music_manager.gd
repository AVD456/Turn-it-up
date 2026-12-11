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
			
	
func set_room(room: int):
	room = clampi(room, 0, ROOM_BPM.size() - 1)
	if room == current:
		return
	switch_to(room)

func switch_to(room : int):
	var first = current == -1
	var last = room == ROOM_BPM.size() - 1
	
	var carry : float = 0.0
	
	if not first:
		carry = Conductor.song_beat
	
	var new_player = _players[room]
	
	if new_player.stream == null:
		push_warning("No track for room %d" % (room + 1))
		return
		
	kill_tween(room)
	
	new_player.volume_db = 0.0 if first else linear_to_db(MIN_LINEAR)
	Conductor.start(new_player, float(ROOM_BPM[room]), 4, carry)
	
	if not first:
		var secs = FINAL_CROSSFADE_SEC if last else CROSSFADE_SEC
		fade(room, 1.0, secs, false)
		fade(current, MIN_LINEAR, secs, true)
		
	current = room
	
func fade(idx: int, to_linear: float, secs: float, stop_after: bool) -> void:
	kill_tween(idx)
	var p = _players[idx]
	var from = maxf(db_to_linear(p.volume_db), MIN_LINEAR)
	var tween = create_tween()
	
	tween.tween_method(
		func(v: float): p.volume_db = linear_to_db(maxf(v, MIN_LINEAR)),
		from, to_linear, secs)
	
	if stop_after:
		tween.tween_callback(p.stop)
		
	tweens[idx] = tween
	
func kill_tween(idx : int):
	var tween = tweens[idx]
	if tween != null and tween.is_valid():
		tween.kill()
	tween[idx] = null
