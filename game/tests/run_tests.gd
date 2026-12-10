extends SceneTree
## Minimal headless test runner.
##   godot --headless --path game -s res://tests/run_tests.gd [-- --filter=<substring>]
## Exits with code 1 if any test fails.

const TEST_ROOT := "res://tests"


func _initialize() -> void:
	var filter := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--filter="):
			filter = arg.trim_prefix("--filter=")

	var passed := 0
	var failed := 0
	for path: String in _find_test_files(TEST_ROOT):
		if not filter.is_empty() and not path.containsn(filter):
			continue
		var script := load(path) as GDScript
		if script == null:
			printerr("FAIL  %s: could not load script" % path)
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var test := script.new() as TestCase
			if test == null:
				printerr("FAIL  %s: does not extend TestCase" % path)
				failed += 1
				break
			test.call(method_name)
			if test.failures.is_empty():
				passed += 1
				print("ok    %s :: %s" % [path.get_file(), method_name])
			else:
				failed += 1
				printerr("FAIL  %s :: %s" % [path.get_file(), method_name])
				for f: String in test.failures:
					printerr("        " + f)

	print("\n%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _find_test_files(dir_path: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	for sub: String in dir.get_directories():
		found.append_array(_find_test_files(dir_path.path_join(sub)))
	for file: String in dir.get_files():
		if file.begins_with("test_") and file.ends_with(".gd"):
			found.append(dir_path.path_join(file))
	return found
