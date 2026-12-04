
extends GdUnitTestSuite

func test_loop_default_count():
	assert_int(CommandTypes.get_loop_count("LOOP")).is_equal(3)

func test_loop_count_with_value():
	assert_bool(CommandTypes.get_loop_count("LOOP:5") == 5).is_true()

func test_loop_count_minimum():
	assert_bool(CommandTypes.get_loop_count("LOOP:1") == 2).is_true()

func test_loop_count_maximum():
	assert_bool(CommandTypes.get_loop_count("LOOP:12") == 9).is_true()

func test_make_loop_command():
	assert_str(CommandTypes.make_loop_cmd(4)).is_equal("LOOP:4")

func test_is_loop_start():
	assert_bool(CommandTypes.is_loop_start("LOOP:3")).is_true()
	assert_bool(CommandTypes.is_loop_start("MOVE_FORWARD")).is_false()

func test_until_default_condition():
	assert_str(CommandTypes.get_until_condition("UNTIL")).is_equal(
		CommandTypes.COND_ON_ANIMAL
	)

func test_until_custom_condition():
	assert_str(CommandTypes.get_until_condition("UNTIL:ON_FOOD")).is_equal("ON_FOOD")

func test_make_until_command():
	assert_str(CommandTypes.make_until_cmd("ON_FOOD")).is_equal("UNTIL:ON_FOOD")

func test_if_default_condition():
	assert_str(CommandTypes.get_if_condition("IF_COND")).is_equal(
		CommandTypes.COND_OBSTACLE_AHEAD
	)

func test_if_custom_condition():
	assert_str(CommandTypes.get_if_condition("IF:ON_FOOD")).is_equal("ON_FOOD")

func test_make_if_command():
	assert_str(CommandTypes.make_if_cmd("ON_FOOD")).is_equal("IF:ON_FOOD")

func test_case_command():
	assert_str(CommandTypes.make_case_cmd("ANIMAL")).is_equal("CASE:ANIMAL")

func test_get_case_value():
	assert_str(CommandTypes.get_case_value("CASE:BLOCKED")).is_equal("BLOCKED")

func test_get_base_type():
	assert_str(CommandTypes.get_base_type("LOOP:5")).is_equal(CommandTypes.LOOP)
	assert_str(CommandTypes.get_base_type("IF:ON_FOOD")).is_equal(CommandTypes.IF_COND)
	assert_str(CommandTypes.get_base_type("CASE:ANIMAL")).is_equal(CommandTypes.CASE)

func test_unlock_next_level():
	var previous_value = LevelData.max_unlocked_level

	LevelData.max_unlocked_level = 1
	LevelData.unlock_next_level(0)

	assert_int(LevelData.max_unlocked_level).is_equal(2)

	LevelData.max_unlocked_level = previous_value


func test_unlock_does_not_go_backwards():
	var previous_value = LevelData.max_unlocked_level

	LevelData.max_unlocked_level = 5
	LevelData.unlock_next_level(0)

	assert_int(LevelData.max_unlocked_level).is_equal(5)

	LevelData.max_unlocked_level = previous_value


func test_unlock_last_level_does_not_exceed_total():
	var previous_value = LevelData.max_unlocked_level

	LevelData.max_unlocked_level = 10
	LevelData.unlock_next_level(9)

	assert_int(LevelData.max_unlocked_level).is_equal(10)

	LevelData.max_unlocked_level = previous_value
