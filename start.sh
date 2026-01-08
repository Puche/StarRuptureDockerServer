#!/bin/bash

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   StarRupture Dedicated Server${NC}"
echo -e "${GREEN}========================================${NC}"

# Configuration variables
STEAM_CMD="/home/steam/steamcmd/steamcmd.sh"
SERVER_DIR="/home/steam/starrupture-server"
SERVER_APPID="3809400"
SERVER_PORT="${SERVER_PORT:-7777}"
QUERY_PORT="${QUERY_PORT:-27015}"
SERVER_NAME="${SERVER_NAME:-StarRupture Server}"
MAX_PLAYERS="${MAX_PLAYERS:-4}"
SERVER_PASSWORD="${SERVER_PASSWORD:-}"
STEAM_USER="${STEAM_USER:-anonymous}"
STEAM_PASS="${STEAM_PASS:-}"

# Start Xvfb for headless operation
echo -e "${YELLOW}Starting virtual display...${NC}"
Xvfb :1 -screen 0 1024x768x16 &
XVFB_PID=$!
sleep 2

# Install/Update server
echo -e "${YELLOW}Checking for server updates...${NC}"

if [ "$STEAM_USER" == "anonymous" ]; then
    $STEAM_CMD \
        +@sSteamCmdForcePlatformType windows \
        +force_install_dir "$SERVER_DIR" \
        +login anonymous \
        +app_update $SERVER_APPID validate \
        +quit
else
    $STEAM_CMD \
        +@sSteamCmdForcePlatformType windows \
        +force_install_dir "$SERVER_DIR" \
        +login "$STEAM_USER" "$STEAM_PASS" \
        +app_update $SERVER_APPID validate \
        +quit
fi

if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to download/update server files!${NC}"
    echo -e "${YELLOW}Note: StarRupture server might require Steam account login instead of anonymous${NC}"
    exit 1
fi

echo -e "${GREEN}Server files updated successfully!${NC}"

# Create DSSettings.txt if it doesn't exist
SETTINGS_FILE="$SERVER_DIR/DSSettings.txt"
if [ ! -f "$SETTINGS_FILE" ]; then
    echo -e "${YELLOW}Creating default DSSettings.txt...${NC}"
    cat > "$SETTINGS_FILE" << EOF
{
    "SessionName": "$SERVER_NAME",
    "SaveGameInterval": "300",
    "StartNewGame": "true",
    "LoadSavedGame": "false",
    "SaveGameName": "AutoSave0.sav"
}
EOF
fi

# Build server launch command
SERVER_ARGS="-Log -MULTIHOME=0.0.0.0 -Port=$SERVER_PORT -QueryPort=$QUERY_PORT -ServerName=\"$SERVER_NAME\""

if [ -n "$MAX_PLAYERS" ]; then
    SERVER_ARGS="$SERVER_ARGS -MaxPlayers=$MAX_PLAYERS"
fi

if [ -n "$SERVER_PASSWORD" ]; then
    SERVER_ARGS="$SERVER_ARGS -ServerPassword=\"$SERVER_PASSWORD\""
fi

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Server Configuration:${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "Server Name: ${YELLOW}$SERVER_NAME${NC}"
echo -e "Game Port: ${YELLOW}$SERVER_PORT${NC} (UDP)"
echo -e "Query Port: ${YELLOW}$QUERY_PORT${NC} (UDP)"
echo -e "Max Players: ${YELLOW}$MAX_PLAYERS${NC}"
echo -e "Server Directory: ${YELLOW}$SERVER_DIR${NC}"
echo -e "${GREEN}========================================${NC}"

# Launch server
echo -e "${YELLOW}Starting StarRupture Server...${NC}"
echo -e "${YELLOW}Launch command: wine64 StarRuptureServerEOS.exe $SERVER_ARGS${NC}"
echo ""
echo -e "${RED}IMPORTANT SETUP STEPS:${NC}"
echo -e "${YELLOW}1. After server starts, you must use the game client to:${NC}"
echo -e "${YELLOW}   - Click 'Manage Server' in the main menu${NC}"
echo -e "${YELLOW}   - Enter server IP:PORT (your_ip:$SERVER_PORT)${NC}"
echo -e "${YELLOW}   - Set a server password${NC}"
echo -e "${YELLOW}   - Click 'Start New Game' to initialize the server${NC}"
echo -e "${YELLOW}2. Then you can join via 'Join Game' -> Dedicated Server${NC}"
echo ""

cd "$SERVER_DIR"
exec wine64 StarRuptureServerEOS.exe $SERVER_ARGS

# Cleanup on exit
trap "kill $XVFB_PID 2>/dev/null" EXIT
