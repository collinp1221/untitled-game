# Open questions

Remove an entry when it's settled, and log the answer in `decisions.md`.

## Design

- **Core loop:** what does a typical session look like? (e.g. hub town → explore/fight → train → repeat)
- **Combat style:** turn-based? Grid tactics (Disgaea-like)? ATB? Real-time action?
- **Perspective:** top-down, side-view, isometric?
- **Party:** single protagonist or a party/roster?
- **Stat list:** which stats exist? Primary vs derived?
- **Number ceiling:** how big should numbers get? (affects D-006)
- **Setting / story / tone:** anything decided?
- **Art style:** pixel art, hand-drawn, other? Who makes the art?

## Technical

- **Project location:** the repo is inside OneDrive. OneDrive sync can fight with
  `.git/` and Godot's `game/.godot/` cache (locked files, sync conflicts). Consider
  moving it to a non-synced folder (e.g. `C:\dev\untitled-game`) and backing up via git remote instead.
- **Save format:** Godot `ConfigFile` / JSON / custom `Resource`? Versioning for save migrations?
