# SURVIVAL KING — Battle Royale Prototype

An Android-first 3D survival shooter prototype made with Godot 4.3.

## Playable prototype features
- 3D arena with solid cover obstacles
- Third-person player and on-screen touch movement controls
- Eight enemies that chase and attack the player
- Fire control with range, cooldown, and ammunition
- Reload control (RELOAD button or hold R on desktop)
- Player health, enemy eliminations, ammo and remaining-enemy HUD
- Win condition, lose condition, and Play Again restart button
- Desktop testing with WASD / arrow keys and Space to fire

## Android controls
- Arrow buttons: move
- FIRE: shoot the nearest enemy in range
- RELOAD: refill ammunition

## Build
Open this project in Godot 4.3 and install the matching Android export templates. The GitHub Actions workflow builds a debug APK when the Android export pipeline succeeds.

## Important status
This is a playable single-player prototype, not a finished commercial battle royale. It does not yet include online matchmaking, a dedicated authoritative multiplayer server, 50 real networked players, character animations, sound, inventory, shrinking safe zone, or production-grade anti-cheat. These need separate implementation and testing.
