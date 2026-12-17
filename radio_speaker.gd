extends Node3D

const DIT = preload("res://assets/audio/dit.wav")
const DAH = preload("res://assets/audio/dah.wav")
@onready var noise_stream: AudioStreamPlayer3D = $NoiseStream

var max_noise_volume: float

var station_players = {}

func _ready() -> void :
	for station: Station in get_tree().get_nodes_in_group("stations"):
		var player = AudioStreamPlayer3D.new()
		player.volume_linear = 0
		player.bus = "SFX"
		station_players[station] = player
		add_child(player)
		station.morse_played.connect(play_morse.bind(player))
		station.audio_played.connect(play_audio.bind(player))

	RadioManager.station_updated.connect(on_station_updated)

	max_noise_volume = noise_stream.volume_linear


func play_morse(symbol: String, player: AudioStreamPlayer3D):
	if symbol == "_":
		player.stream = DAH
		player.play()
	elif symbol == ".":
		player.stream = DIT
		player.play()

func play_audio(audio: AudioStream, offset: float, player: AudioStreamPlayer3D):
	if audio:
		player.stream = audio
		player.play(offset)
	else:
		player.stop()


func on_station_updated(station: Station):
	for player in station_players.values():
		player.volume_linear = 0.0


func _process(delta: float) -> void :
	var target_noise = max_noise_volume * (1 - RadioManager.get_tuning_amount()) + 0.03
	noise_stream.volume_linear = move_toward(noise_stream.volume_linear, target_noise, 5 * delta)

	if RadioManager.current_station:
		var station_player = station_players[RadioManager.current_station]
		station_player.volume_linear = move_toward(station_player.volume_linear, RadioManager.get_tuning_amount(), 5 * delta)

		if station_player.playing and station_player.stream != null and station_player.stream.resource_path == "res://assets/audio/numbers.ogg":
			# Playback cursor, adjusted conservatively for audible output latency.
			var position: float = maxf(0.0, station_player.get_playback_position() - AudioServer.get_output_latency())
			RadioSubtitles.update_number_audio(position)
			return

	RadioSubtitles.end_number_audio()
