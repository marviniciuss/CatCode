
extends GdUnitTestSuite

class MockBoard extends Node:
	var width := 4
	var height := 4
	var obstacles: Array[Vector2i] = []

	func is_valid_cell(p: Vector2i) -> bool:
		return p.x >= 0 and p.y >= 0 and p.x < width and p.y < height

	func is_obstacle(p: Vector2i) -> bool:
		return p in obstacles

	func grid_to_world(p: Vector2i) -> Vector2:
		return Vector2(p.x * 64, p.y * 64)


var board: MockBoard
var robot: Robot


func before_test() -> void:
	board = MockBoard.new()
	add_child(board)

	robot = Robot.new()
	add_child(robot)

	robot.setup(Vector2i(1, 1), Vector2i.RIGHT, board)


func after_test() -> void:
	if is_instance_valid(robot):
		robot.queue_free()

	if is_instance_valid(board):
		board.queue_free()


func test_setup_defines_initial_state() -> void:
	assert_int(robot.grid_pos.x).is_equal(1)
	assert_int(robot.grid_pos.y).is_equal(1)
	assert_bool(robot.facing_dir == Vector2i.RIGHT).is_true()
	assert_bool(robot.is_carrying_item).is_false()


func test_turn_left_changes_direction() -> void:
	robot.turn_left()
	var result: Dictionary = await robot.action_finished

	assert_bool(result.get("success", false)).is_true()
	assert_bool(robot.facing_dir == Vector2i.UP).is_true()


func test_turn_right_changes_direction() -> void:
	robot.turn_right()
	var result: Dictionary = await robot.action_finished

	assert_bool(result.get("success", false)).is_true()
	assert_bool(robot.facing_dir == Vector2i.DOWN).is_true()


func test_move_forward_updates_position() -> void:
	robot.move_forward()
	var result: Dictionary = await robot.action_finished

	assert_bool(result.get("success", false)).is_true()
	assert_bool(robot.grid_pos == Vector2i(2, 1)).is_true()


func test_reset_restores_initial_state() -> void:
	robot.move_forward()
	await robot.action_finished

	robot.turn_left()
	await robot.action_finished

	robot.reset_to_start()

	assert_bool(robot.grid_pos == Vector2i(1, 1)).is_true()
	assert_bool(robot.facing_dir == Vector2i.RIGHT).is_true()
	assert_bool(robot.is_carrying_item).is_false()
