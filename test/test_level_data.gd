
extends GdUnitTestSuite

func test_default_levels_count():
	var levels = LevelData.get_default_levels()

	assert_int(levels.size()).is_equal(10)

func test_first_level_configuration():
	var levels = LevelData.get_default_levels()
	var level = levels[0]

	assert_str(level.level_id).is_equal("c1_l1")
	assert_int(level.grid_width).is_equal(6)
	assert_int(level.grid_height).is_equal(6)
	assert_int(level.max_commands).is_equal(20)

func test_first_level_robot_position():
	var level = LevelData.get_default_levels()[0]

	assert_bool(level.robot_start_pos == Vector2i(0, 0)).is_true()
	assert_bool(level.robot_start_dir == Vector2i(1, 0)).is_true()

func test_first_level_food_position():
	var level = LevelData.get_default_levels()[0]

	assert_bool(level.food_pos == Vector2i(4, 1)).is_true()

func test_first_level_animal_position():
	var level = LevelData.get_default_levels()[0]

	assert_bool(level.animal_pos == Vector2i(5, 4)).is_true()

func test_first_level_obstacles():
	var level = LevelData.get_default_levels()[0]

	assert_bool(Vector2i(2, 2) in level.obstacles).is_true()

func test_first_level_allowed_commands():
	var level = LevelData.get_default_levels()[0]

	assert_bool(CommandTypes.MOVE_FORWARD in level.allowed_commands).is_true()
	assert_bool(CommandTypes.TURN_LEFT in level.allowed_commands).is_true()
	assert_bool(CommandTypes.COLLECT in level.allowed_commands).is_true()
	assert_bool(CommandTypes.FEED in level.allowed_commands).is_true()

func test_level_six_has_conditionals():
	var level = LevelData.get_default_levels()[5]

	assert_bool(CommandTypes.LOOP in level.allowed_commands).is_true()
	assert_bool(CommandTypes.IF_COND in level.allowed_commands).is_true()

func test_level_nine_has_switch():
	var level = LevelData.get_default_levels()[8]

	assert_bool(CommandTypes.SWITCH in level.allowed_commands).is_true()
	assert_bool(CommandTypes.CASE in level.allowed_commands).is_true()

func test_level_ten_has_functions():
	var level = LevelData.get_default_levels()[9]

	assert_bool(CommandTypes.FUNC_DEF in level.allowed_commands).is_true()
	assert_bool(CommandTypes.FUNC_CALL in level.allowed_commands).is_true()

func test_unlock_next_level():
	LevelData.max_unlocked_level = 1

	LevelData.unlock_next_level(0)

	assert_int(LevelData.max_unlocked_level).is_equal(2)

func test_unlock_does_not_go_backwards():
	LevelData.max_unlocked_level = 5

	LevelData.unlock_next_level(0)

	assert_int(LevelData.max_unlocked_level).is_equal(5)

func test_unlock_last_level_does_not_exceed_total():
	LevelData.max_unlocked_level = 10

	LevelData.unlock_next_level(9)

	assert_int(LevelData.max_unlocked_level).is_equal(10)
