extends Node

var music_stream_1 : AudioStreamPlayer
var ambient_music_stream : AudioStreamPlayer
var ambient_music_stream_2 : AudioStreamPlayer
var ovani_player : OvaniPlayer

# 当节点首次进入场景树时调用
func _ready() -> void:
	ovani_player = OvaniPlayer.new()
	music_stream_1 = AudioStreamPlayer.new()
	ambient_music_stream = AudioStreamPlayer.new()
	ambient_music_stream_2 = AudioStreamPlayer.new()
	
	# 将每个流设置为 "Music" 总线
	music_stream_1.bus = "Music"
	ambient_music_stream.bus = "Music"
	ambient_music_stream_2.bus = "Music"
	

	add_child(music_stream_1)
	add_child(ambient_music_stream)
	add_child(ambient_music_stream_2)
	add_child(ovani_player)


var tween : Tween
func play_music(music: AudioStream, delay := 0.0, fade_duration := 5.0):
	if !music_stream_1.playing:
		music_stream_1.volume_db = linear_to_db(1.0)
		music_stream_1.stream = music
		music_stream_1.play(delay)
	else:
		await fade_music_stream(music_stream_1, fade_duration)
		play_music(music, fade_duration)

	
func play_ambient_music(music: AudioStream, fade_duration := 5.0):
	if !ambient_music_stream.playing:
		ambient_music_stream.volume_db = linear_to_db(1.0)
		ambient_music_stream.stream = music
		ambient_music_stream.play(0.0)
	else:
		await fade_music_stream(ambient_music_stream, fade_duration)
		play_ambient_music(music, fade_duration)

func fade_music_stream(music_stream: AudioStreamPlayer, fade_duration := 5.0):
	tween = get_tree().create_tween()
	tween.tween_property(music_stream, "volume_db", linear_to_db(0.0), fade_duration)
	tween.tween_callback(music_stream.stop)
	await tween.finished

func stop_all_music():
	music_stream_1.stop()
	ambient_music_stream.stop()
	ambient_music_stream_2.stop()
	ovani_player.FadeVolume(-80, 0.1)
