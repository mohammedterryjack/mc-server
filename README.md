# Minecraft Server

Dockerized Minecraft Java Edition server - easy to run and manage.

## Quick Start

**Start the server:**
```bash
make start
```

**Check logs if something goes wrong:**
```bash
make logs
```

**Restart the server:**
```bash
make restart
```

That's it! 🎮

## Connect to Server

- **Local network:** `<your-mac-ip>:25565`
- **Same machine:** `localhost:25565`

## What You Get

- ✅ Latest Minecraft version (auto-updates)
- ✅ 2GB RAM (configurable)
- ✅ World data saved in `./minecraft-data/`
- ✅ Easy management with `make` commands

## All Available Commands

```bash
make start      # Start the server
make stop       # Stop the server
make restart    # Restart the server
make logs       # View live logs
make status     # Check if running
make version    # Show Minecraft version
make update     # Update to latest Minecraft version
make backup     # Backup world data
```

## World Files

All server data is in `./minecraft-data/`:
- `world/` - Your world
- `server.properties` - Server settings
- `logs/` - Server logs

## Requirements

- Docker
- Docker Compose
