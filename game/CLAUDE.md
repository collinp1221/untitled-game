# Godot project conventions

Godot 4, GDScript. `res://` = this `game/` folder.

## Layout

```
project.godot
autoload/        global singletons (add only when really needed, and register them in project.godot)
systems/<name>/  pure game logic: RefCounted classes, no Nodes, no scene access
scenes/<name>/   scenes + their scripts (presentation and input only)
data/            content as .tres Resources (items, enemies, tuning)
assets/          art/audio (imported by Godot)
tests/           test runner + tests, mirroring source paths (tests/systems/test_stat.gd)
```

## GDScript style

- **Static typing everywhere**: typed vars, params, returns, typed arrays
  (`Array[StatModifier]`). The project warns on untyped declarations, so treat warnings as errors to fix.
- `snake_case` files, functions and vars. `PascalCase` for `class_name` and enums. `UPPER_SNAKE` for consts.
- One `class_name` per logic file, named after the file (`stat_modifier.gd` → `StatModifier`).
- Private members start with `_`.
- Doc comments with `##` on classes and public methods.
- Use signals for "something changed" and don't poll. Logic classes emit signals; scenes connect to them.
- **Avoid reference cycles** (RefCounted has no cycle collector). When connecting a
  signal, connect a bound method and bind ids, not objects. Don't use a lambda that
  captures `self` or the emitter. The test run prints `ObjectDB instances were leaked`
  if a cycle slips in. Treat that as a bug.
- StringName literals (`&"foo"`) for ids and sources.
- Placeholder numbers get `# TODO(tuning)`.

## Tests

- Test files: `tests/**/test_*.gd`, `extends TestCase`. Each `func test_*() -> void` is one test.
- Asserts: `assert_eq`, `assert_almost_eq` (use it for floats), `assert_true`, `assert_false`.
- A new instance is made per test method, so tests don't share state.
- Run with `./tools/test.ps1`. After adding a new `class_name`, run it with `-Import`
  so the global class cache picks it up (otherwise you get "Could not find type" errors).

## Editing scenes (.tscn) by hand

- Fine for simple scenes. Keep `[ext_resource]` ids consistent with their uses.
- Don't invent `uid="uid://..."` values. Leave them out and Godot will add them.
- Prefer building complex or dynamic UI in code, or ask the user to lay it out in the editor.
- Godot 4.4+ creates `*.gd.uid` files next to scripts. Commit them, and move or rename them along with their script.
