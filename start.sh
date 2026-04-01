#!/bin/bash

# Download server jar if it doesn't exist or is empty
if [ ! -s "server.jar" ]; then
    echo "Downloading Minecraft server jar..."

    # Remove empty/corrupt jar if it exists
    rm -f server.jar

    # Get manifest
    MANIFEST_URL="https://launchermeta.mojang.com/mc/game/version_manifest.json"
    MANIFEST=$(curl -s "$MANIFEST_URL")

    # Determine version to download
    if [ "$MINECRAFT_VERSION" = "latest" ]; then
        VERSION=$(echo "$MANIFEST" | jq -r '.latest.release')
        echo "Latest Minecraft version: $VERSION"
    else
        VERSION="$MINECRAFT_VERSION"
        echo "Downloading Minecraft $VERSION..."
    fi

    # Get version-specific manifest URL
    VERSION_URL=$(echo "$MANIFEST" | jq -r ".versions[] | select(.id==\"$VERSION\") | .url")

    if [ -z "$VERSION_URL" ] || [ "$VERSION_URL" = "null" ]; then
        echo "ERROR: Could not find version $VERSION"
        exit 1
    fi

    echo "Fetching version manifest..."
    VERSION_DATA=$(curl -s "$VERSION_URL")

    # Get server jar download URL
    SERVER_URL=$(echo "$VERSION_DATA" | jq -r '.downloads.server.url')

    if [ -z "$SERVER_URL" ] || [ "$SERVER_URL" = "null" ]; then
        echo "ERROR: Could not find server download URL"
        exit 1
    fi

    echo "Downloading server jar from: $SERVER_URL"
    curl -L -o server.jar "$SERVER_URL"

    # Verify the download
    if [ ! -s "server.jar" ]; then
        echo "ERROR: Failed to download server.jar"
        exit 1
    fi

    echo "Server jar downloaded successfully!"
fi

# Accept EULA if environment variable is set
if [ "$EULA" = "true" ]; then
    echo "eula=true" > eula.txt
fi

# Start the server
echo "Starting Minecraft server with ${MEMORY_SIZE} memory..."
exec java -Xmx${MEMORY_SIZE} -Xms${MEMORY_SIZE} -jar server.jar nogui
