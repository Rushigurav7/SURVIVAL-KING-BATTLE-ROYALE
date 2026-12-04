# Edgegap server build setup

This repository now includes a Linux Dedicated Server export preset and a Dockerfile.

## GitHub Actions setup

1. In Edgegap, create a Registry Profile and copy its registry username and password/token. Do not put credentials in source files.
2. In GitHub repository Settings -> Secrets and variables -> Actions, add secrets:
   - EDGEGAP_REGISTRY_USERNAME
   - EDGEGAP_REGISTRY_PASSWORD
3. Add repository variable:
   - EDGEGAP_IMAGE_REPOSITORY = the image repository path you choose in Edgegap (for example, survival-king/server).
4. Run Actions -> Build and publish SURVIVAL KING Linux server -> Run workflow.

The workflow exports Godot 4.3 Linux Dedicated Server, builds the Docker image and pushes it to registry.edgegap.com using the configured credentials. The pushed tag is the commit SHA.

## Edgegap version form

After a successful workflow:
- Runtime: Godot (if available) or Custom Runtime; the image itself is a Linux container.
- Transport: UDP.
- Container image: registry.edgegap.com/<your-image-repository>
- Tag: the full Git commit SHA from the successful workflow.
- Port: 2456 UDP.

Do not deploy until the workflow succeeds and the image/tag exist in the registry.

## Current game limitations

This is an early ENet position-sync prototype, not a production 50-player battle royale server. HP, weapons, firing, damage, loot, match state, authentication, matchmaking, anti-cheat, reconnects and load testing still need implementation. A successful container build does not prove multiplayer gameplay works.
