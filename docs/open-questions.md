# Open questions

Remove an entry when it's settled, and log the answer in `decisions.md`.

## Design

- **Core loop details:** proposals P1–P6 in `design/core-loop.md` are waiting on the user.
- **Training pacing:** what stops the player from training forever? (energy, caps raised by progress, diminishing returns, nothing)
- **Combat interaction:** how much can the player do during an auto-battle? (core-loop P5)
- **World map form:** FF-style tiles, free-roam, or node-based?
- **Perspective:** top-down, side-view, isometric?
- **Party:** single protagonist or a party/roster?
- **Stat list:** which stats exist? Primary vs derived? How do skills map to stats?
- **Number ceiling:** how big should numbers get? (affects D-006)
- **Setting / story / tone:** anything decided?
- **Art style:** pixel art, hand-drawn, other? Who makes the art?

## Technical

- **Save format:** Godot `ConfigFile` / JSON / custom `Resource`? Versioning for save migrations?
