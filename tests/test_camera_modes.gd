extends SceneTree

const PlayerControllerScript = preload("res://scripts/player_controller.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var player = PlayerControllerScript.new()
	root.add_child(player)
	await process_frame
	_check(player.camera_mode == PlayerControllerScript.CAMERA_FIRST_PERSON, "camera starts in first person")
	_check(is_equal_approx(player.camera_arm.spring_length, 0.0), "first person keeps camera at the eye pivot")
	_check(player.set_camera_mode(PlayerControllerScript.CAMERA_THIRD_PERSON_BACK), "rear third-person mode can be selected")
	_check(is_equal_approx(player.camera_arm.spring_length, PlayerControllerScript.THIRD_PERSON_DISTANCE), "rear camera uses configured follow distance")
	_check(is_zero_approx(player.camera.rotation.y), "rear camera looks in the player forward direction")
	_check(player.set_camera_mode(PlayerControllerScript.CAMERA_THIRD_PERSON_FRONT), "front third-person mode can be selected")
	_check(is_equal_approx(player.camera.rotation.y, PI), "front camera faces back toward the player")
	_check(is_equal_approx(player.camera_arm.spring_length, PlayerControllerScript.THIRD_PERSON_DISTANCE), "front camera uses collision arm")
	_check(player.cycle_camera_mode() == PlayerControllerScript.CAMERA_FIRST_PERSON, "camera cycle returns from front to first person")
	_check(not player.set_camera_mode(99), "invalid camera mode is rejected")
	_check(player.camera_mode_name() == "Primeira pessoa", "camera mode has a readable label")
	_check(player.camera_arm.collision_mask == 1, "third-person arm collides with world geometry")
	print("CAMERA_MODE_TESTS: %d checks, %d failures" % [checks, failures])
	player.queue_free()
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
