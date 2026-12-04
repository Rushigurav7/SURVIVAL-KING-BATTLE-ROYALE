# SURVIVAL KING — Public Online Server Setup

The game currently uses Godot ENet over UDP. Clients enter a public IPv4 address or DNS name and UDP port **2456** in the lobby.

## Requirements

- A Linux VPS with a public IPv4 address
- Godot 4.3 export templates and a Linux server build of this project
- Inbound **UDP 2456** allowed in both the VPS firewall and cloud-provider firewall
- Keep the server process running while players connect

## Start the dedicated server

Export a Linux build from this Godot project, upload it to the VPS, then run:

```bash
chmod +x ./SURVIVAL_KING.x86_64
./SURVIVAL_KING.x86_64 --headless -- --server
```

The game code listens on UDP port 2456 and allows up to 50 ENet connections.

Example UFW rule:

```bash
sudo ufw allow 2456/udp
sudo ufw status
```

Also add the same UDP rule in the VPS provider's network/security firewall. TCP port 2456 is not a substitute.

## Connect Android clients

1. Start the dedicated server and confirm its log says it is listening on UDP 2456.
2. On each phone, open the lobby's Online Server panel.
3. Enter the VPS public IP address or DNS name.
4. Enter port 2456 and tap **JOIN ONLINE SERVER**.
5. Test with two phones using different internet connections.

## Current limitations

This is an early ENet connection and player-position synchronization prototype. It does not yet synchronize authoritative health, weapons, firing, damage, loot, match state, anti-cheat, accounts, matchmaking, or reconnects. A 50-connection limit is only a connection cap, not proof that a 50-player match is production-ready. Do not expose this prototype as a public competitive service until server-side game authority and security are implemented and load-tested.

The repository's GitHub Actions workflow does not provision or host a public game server. A VPS must be obtained and configured separately.
