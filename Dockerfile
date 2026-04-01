FROM eclipse-temurin:21-jdk

# Set working directory
WORKDIR /minecraft

# Install curl and jq for downloading server jar
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl jq && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set environment variables
ENV MINECRAFT_VERSION=latest \
    MEMORY_SIZE=2G \
    SERVER_PORT=25565

# Accept EULA by default (can be overridden)
ENV EULA=true

# Create volume for persistent data
VOLUME ["/minecraft"]

# Expose Minecraft port
EXPOSE ${SERVER_PORT}

# Download server jar and start script
COPY start.sh /minecraft/start.sh
RUN chmod +x /minecraft/start.sh

# Run the start script
CMD ["/minecraft/start.sh"]
