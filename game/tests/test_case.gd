class_name TestCase
extends RefCounted
## Base class for tests. Run by tests/run_tests.gd: every `test_*` method on a
## `tests/**/test_*.gd` script is one test, run on a fresh instance.

var failures: PackedStringArray = []


func assert_true(condition: bool, msg: String = "") -> void:
	if not condition:
		_fail("expected true", msg)


func assert_false(condition: bool, msg: String = "") -> void:
	if condition:
		_fail("expected false", msg)


func assert_eq(actual: Variant, expected: Variant, msg: String = "") -> void:
	if actual != expected:
		_fail("expected %s, got %s" % [var_to_str(expected), var_to_str(actual)], msg)


func assert_almost_eq(actual: float, expected: float, epsilon: float = 0.0001, msg: String = "") -> void:
	if absf(actual - expected) > epsilon:
		_fail("expected %s (±%s), got %s" % [expected, epsilon, actual], msg)


func _fail(what: String, msg: String) -> void:
	failures.append(what if msg.is_empty() else "%s: %s" % [msg, what])
