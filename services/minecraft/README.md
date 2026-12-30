# Minecraft (COBBLEVERSE)

A modded Fabric server with the COBBLEVERSE modpack (Pokémon inside Minecraft) for me and my friends.

| | |
| --- | --- |
| **Access** | Public through playit.gg |
| **Port** | 25565 |

## Notes on the config

- Uses the [itzg/minecraft-server](https://github.com/itzg/docker-minecraft-server) image with `TYPE: MODRINTH`. It downloads the modpack and the right mods by itself.
- Pinned to the `java21` image, because Cobblemon needs exactly Java 21.
- `MODRINTH_EXCLUDE_FILES: c2me` because that mod wanted Java 25 and crashed the server. `MODRINTH_FORCE_INCLUDE_FILES: athena,fusion` adds two libraries the server needs but the modpack marked as client-only.
- `ONLINE_MODE: TRUE`, so only real Minecraft accounts can join.
- `restart: "no"`: it doesn't start with the server. Family turns it on from the [control panel](https://github.com/Gabe-AGS/minecraft-control-panel) when someone wants to play.
- The `backups` container (itzg/mc-backup) saves the world every 6 hours over RCON and deletes backups older than 7 days.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
