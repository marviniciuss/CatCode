
extends GdUnitTestSuite

func test_audio_players_are_created():
	var manager = AudioManager.new()

	manager._setup_players()

	assert_object(manager.bgm_player).is_not_null()
	assert_object(manager.sfx_player).is_not_null()

	manager.free()

func test_bgm_player_configuration():
	var manager = AudioManager.new()

	manager._setup_players()

	assert_str(manager.bgm_player.name).is_equal("BGMPlayer")
	assert_float(manager.bgm_player.volume_db).is_equal(-4.0)

	manager.free()

func test_sfx_player_configuration():
	var manager = AudioManager.new()

	manager._setup_players()

	assert_str(manager.sfx_player.name).is_equal("SFXPlayer")

	manager.free()

func test_play_bgm_changes_stream():
	var manager = AudioManager.new()
	manager._setup_players()

	var stream = AudioStreamGenerator.new()

	manager._play_bgm(stream)

	assert_object(manager.bgm_player.stream).is_equal(stream)

	manager.free()

func test_play_sfx_changes_stream():
	var manager = AudioManager.new()
	manager._setup_players()

	var stream = AudioStreamGenerator.new()

	manager._play_sfx(stream)

	assert_object(manager.sfx_player.stream).is_equal(stream)

	manager.free()

func test_play_sfx_can_stop_bgm():
	var manager = AudioManager.new()
	manager._setup_players()

	var bgm = AudioStreamGenerator.new()
	var sfx = AudioStreamGenerator.new()

	manager._play_bgm(bgm)
	manager._play_sfx(sfx, true)

	assert_bool(manager._current_bgm == null).is_true()
	assert_bool(manager.bgm_player.stream_paused or not manager.bgm_player.playing).is_true()

	manager.free()

func test_same_bgm_stream_is_not_restarted():
	var manager = AudioManager.new()
	manager._setup_players()

	var stream = AudioStreamGenerator.new()

	manager._play_bgm(stream)
	manager._play_bgm(stream)

	assert_object(manager.bgm_player.stream).is_equal(stream)

	manager.free()
