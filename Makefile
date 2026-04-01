.PHONY: help build start stop restart logs console status clean rebuild update

# Default target
help:
	@echo "Minecraft Server Management"
	@echo "============================"
	@echo ""
	@echo "Available commands:"
	@echo "  make start     - Start the Minecraft server"
	@echo "  make stop      - Stop the Minecraft server"
	@echo "  make restart   - Restart the Minecraft server"
	@echo "  make logs      - View server logs (follow mode)"
	@echo "  make console   - Attach to server console (Ctrl+P, Ctrl+Q to detach)"
	@echo "  make status    - Check server status"
	@echo "  make build     - Build the Docker image"
	@echo "  make rebuild   - Rebuild and restart the server"
	@echo "  make clean     - Stop and remove container (keeps data)"
	@echo "  make purge     - Stop, remove container AND delete all data (WARNING: destructive!)"
	@echo "  make backup    - Create a backup of the server data"
	@echo "  make update    - Update to the latest Minecraft version"
	@echo "  make version   - Show current Minecraft version"
	@echo ""

# Build the Docker image
build:
	@echo "Building Minecraft server image..."
	docker-compose build

# Start the server
start:
	@echo "Starting Minecraft server..."
	docker-compose up -d
	@echo "Server started! Use 'make logs' to view output"

# Stop the server
stop:
	@echo "Stopping Minecraft server..."
	docker-compose down
	@echo "Server stopped"

# Restart the server
restart:
	@echo "Restarting Minecraft server..."
	docker-compose restart
	@echo "Server restarted"

# View logs
logs:
	@echo "Viewing server logs (Ctrl+C to exit)..."
	docker-compose logs -f

# Attach to console
console:
	@echo "Attaching to server console..."
	@echo "Press Ctrl+P then Ctrl+Q to detach without stopping the server"
	@echo ""
	docker attach minecraft-server

# Check server status
status:
	@echo "Minecraft Server Status:"
	@docker-compose ps
	@echo ""
	@echo "Docker Volume Info:"
	@docker volume inspect minecraft-data 2>/dev/null || echo "Volume not created yet"

# Clean up (stop and remove container, keep data)
clean:
	@echo "Stopping and removing container..."
	docker-compose down
	@echo "Container removed (data preserved in volume)"

# Rebuild the image and restart
rebuild:
	@echo "Rebuilding and restarting server..."
	docker-compose down
	docker-compose build --no-cache
	docker-compose up -d
	@echo "Server rebuilt and restarted"

# Update to latest version
update:
	@echo "Updating to latest Minecraft version..."
	docker-compose down
	docker exec minecraft-server rm -f /minecraft/server.jar 2>/dev/null || true
	docker volume inspect minecraft-data >/dev/null 2>&1 && \
		docker run --rm -v minecraft-data:/data alpine rm -f /data/server.jar || true
	docker-compose build --no-cache
	docker-compose up -d
	@echo "Server updated and restarted"

# Backup server data
backup:
	@echo "Creating backup..."
	@mkdir -p ./backups
	@BACKUP_FILE="backups/minecraft-backup-$$(date +%Y%m%d-%H%M%S).tar.gz"; \
	docker run --rm -v minecraft-data:/data -v $$(pwd)/backups:/backup alpine \
		tar czf /backup/$$(basename $$BACKUP_FILE) -C /data . && \
	echo "Backup created: $$BACKUP_FILE"

# Purge everything (WARNING: deletes all data)
purge:
	@echo "WARNING: This will delete ALL server data including worlds!"
	@echo "Press Ctrl+C within 5 seconds to cancel..."
	@sleep 5
	@echo "Purging server and data..."
	docker-compose down -v
	@echo "All data purged"

# Show Minecraft version
version:
	@echo "Minecraft Server Version:"
	@docker-compose logs 2>/dev/null | grep -i "minecraft server version" | tail -1 || echo "Server not started yet"
	@echo ""
	@echo "Configured version in docker-compose.yml:"
	@grep "VERSION=" docker-compose.yml | sed 's/.*VERSION=/  /'
