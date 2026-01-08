#!/bin/bash

# StarRupture Server Quick Install Script
# This script will set up the server with minimal user input

set -e

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  StarRupture Server Installer${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed!"
    print_info "Install Docker first: https://docs.docker.com/engine/install/ubuntu/"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed!"
    print_info "Install Docker Compose first: sudo apt install docker-compose"
    exit 1
fi

print_success "Docker and Docker Compose found!"

# Create directories
print_info "Creating directories..."
mkdir -p data logs backups
print_success "Directories created!"

# Make scripts executable
print_info "Setting permissions..."
chmod +x start.sh manage.sh
print_success "Permissions set!"

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    print_info "Creating .env file..."
    cp .env.example .env
    print_warning "Please edit .env file with your settings!"
    print_info "Important: You may need to set your Steam username and password!"
fi

# Get server configuration
echo ""
print_info "Server Configuration"
echo ""

read -p "Enter server name [StarRupture Server]: " server_name
server_name=${server_name:-StarRupture Server}

read -p "Enter game port [7777]: " game_port
game_port=${game_port:-7777}

read -p "Enter query port [27015]: " query_port
query_port=${query_port:-27015}

read -p "Enter max players [4]: " max_players
max_players=${max_players:-4}

read -p "Enter Steam username [anonymous]: " steam_user
steam_user=${steam_user:-anonymous}

if [ "$steam_user" != "anonymous" ]; then
    read -sp "Enter Steam password: " steam_pass
    echo ""
else
    steam_pass=""
    print_warning "Note: Anonymous login may not work for StarRupture!"
fi

# Update .env file
cat > .env << EOF
# StarRupture Server Configuration
SERVER_NAME=$server_name
SERVER_PORT=$game_port
QUERY_PORT=$query_port
MAX_PLAYERS=$max_players
SERVER_PASSWORD=

# Steam Credentials
STEAM_USER=$steam_user
STEAM_PASS=$steam_pass

# System Settings
PUID=$(id -u)
PGID=$(id -g)
EOF

print_success ".env file configured!"

# Configure firewall
echo ""
read -p "Configure firewall (UFW)? (y/N): " configure_firewall
if [[ $configure_firewall == [yY] ]]; then
    print_info "Configuring UFW..."
    sudo ufw allow ${game_port}/udp comment 'StarRupture Game'
    sudo ufw allow ${query_port}/udp comment 'StarRupture Query'
    print_success "Firewall configured!"
    print_warning "Don't forget to forward ports on your router!"
else
    print_warning "Remember to manually open ports ${game_port} and ${query_port} (UDP)!"
fi

# Build Docker image
echo ""
read -p "Build Docker image now? (y/N): " build_now
if [[ $build_now == [yY] ]]; then
    print_info "Building Docker image (this may take several minutes)..."
    docker-compose build
    print_success "Docker image built!"
    
    read -p "Start server now? (y/N): " start_now
    if [[ $start_now == [yY] ]]; then
        docker-compose up -d
        print_success "Server started!"
        echo ""
        print_warning "IMPORTANT SETUP STEPS:"
        echo "1. Open StarRupture game client"
        echo "2. Go to 'Manage Server' in main menu"
        echo "3. Enter server IP: YOUR_IP:${game_port}"
        echo "4. Set server password"
        echo "5. Click 'Start New Game'"
        echo "6. Then you can join via 'Join Game' -> 'Dedicated Server'"
        echo ""
        print_info "View logs with: ./manage.sh logs"
    fi
fi

echo ""
print_success "Installation complete!"
echo ""
print_info "Useful commands:"
echo "  ./manage.sh start    - Start server"
echo "  ./manage.sh stop     - Stop server"
echo "  ./manage.sh logs     - View logs"
echo "  ./manage.sh status   - Check status"
echo "  ./manage.sh backup   - Create backup"
echo "  ./manage.sh help     - Show all commands"
echo ""
print_info "Server files location: $(pwd)/data"
print_info "Server logs: $(pwd)/logs"
print_info "Backups: $(pwd)/backups"
echo ""
