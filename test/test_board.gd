extends GdUnitTestSuite

func test_board_script_exists():
	var board_script = load("res://scenes/board/board.gd")

	assert_object(board_script).is_not_null()
