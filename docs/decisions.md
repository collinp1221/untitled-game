# Decision log

Append-only. To change a decision, add a new entry that supersedes the old one,
and mark the old one `Superseded by D-xxx`.

---

### D-001: Engine is Godot 4 with GDScript (2026-12-09)
Installed version: 4.7.2 (via winget).
Free, lightweight and strong at 2D. Scenes and scripts are plain text, so AI
tooling can read and edit nearly everything, and it runs headless for automated
tests. GDScript over C# because it's the engine's first-class language, iterates
faster, and has the most examples and docs.

### D-002: 2D (2026-12-09)
Most practical for a systems-heavy RPG, and faster to iterate on. Art style undecided.

### D-003: Godot project lives in `game/` (2026-12-09)
Keeps docs and tooling out of Godot's resource scanning, and keeps the repo root tidy.

### D-004: Game logic is separate from presentation (2026-12-09)
Rules live in node-free `RefCounted` classes under `game/systems/`, so they can be
tested headless. Scenes only present state. Matters more than usual here because
the game is dominated by interacting numeric systems.

### D-005: Built-in minimal test runner instead of GUT/gdUnit4 (2026-12-09)
No third-party dependencies to install or keep up to date. Covers plain logic
tests. Revisit if we need scene, input or async testing (gdUnit4 would be the candidate).

### D-006: Stat values are `float` (provisional) (2026-12-09)
64-bit floats reach ~1e308, which is enough for Disgaea-scale escalation. They
lose integer precision above ~9e15, which is fine for display but not for
exact counts. Revisit if numbers need to go beyond 1e308 (that would need a
mantissa/exponent BigNumber type) or if exact huge integers matter.

### D-007: Repo lives at `C:\dev\untitled-game`, outside OneDrive (2026-12-09)
OneDrive sync conflicts with `.git/` and Godot's `.godot/` cache. Backups should
come from a git remote instead (not set up yet).

### D-008: Three pillars: Training, Exploration, Combat (2026-12-09)
Training is the heart and the "real" game: minigames whose scores become
skill/stat XP (like Swords & Souls and Cauldron). Combat is the reason to train:
turn-based, with auto-battle at least as an option and possibly some player
input. Exploration happens on a world map with towns and dungeons, full of
hidden rewards. Details are in `design/core-loop.md`.
