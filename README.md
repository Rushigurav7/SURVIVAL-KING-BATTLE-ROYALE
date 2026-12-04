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


## Internet multiplayer prototype (early networking layer)

The lobby now has a **JOIN ONLINE SERVER** field. It uses Godot 4 ENet over UDP and accepts a public IPv4 address or DNS name plus port (default **2456**). The server code is configured for up to **50 connections**.

### Run a public test server

1. Use a VPS/cloud machine with a public IPv4 address (a private home Wi-Fi address will not work for players on other networks).
2. Install the matching Godot 4.3 runtime on that machine and copy/clone this project.
3. Allow inbound **UDP port 2456** in both the VPS firewall and cloud firewall/security group.
4. Start the project in headless server mode:
   `godot --headless --path /path/to/SURVIVAL-KING-BATTLE-ROYALE -- --server`
5. On each Android game, enter the VPS public IP/domain, keep port 2456, and tap **JOIN ONLINE SERVER**.

### Current multiplayer limitations

This is only the first connection/player-presence prototype: clients can connect through different internet connections and see remote player capsules with position updates. Combat, enemy AI, loot, match state, matchmaking, player authentication, anti-cheat, reconnect handling, and authoritative 50-player battle simulation are **not yet synchronized/production-ready**. Do not expose a public competitive server or treat this as a finished online game yet. A real release needs server-authoritative gameplay and load/security testing.

## Important status
This is an early 3D battle royale prototype, not a finished commercial battle royale. The ENet connection/player-presence layer is experimental and does not yet provide synchronized competitive combat or an authoritative 50-player server. Several visual/gameplay systems are simplified prototypes and require further implementation and testing.
