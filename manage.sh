#!/bin/bash

# StarRupture Server Management Script
# Usage: ./manage.sh [command]

set -e

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
COMPOSE_FILE="docker-compose.yml"
BACKUP_DIR="backups"

# Functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  StarRupture Server Manager${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# Command functions
start_server() {
    print_info "Starting StarRupture server..."
    docker-compose up -d
    print_success "Server started! Use 'logs' command to view output."
    print_warning "Remember: You must configure the server from the game client using 'Manage Server' option!"
}

stop_server() {
    print_info "Stopping StarRupture server..."
    docker-compose stop
    print_success "Server stopped."
}

restart_server() {
    print_info "Restarting StarRupture server..."
    docker-compose restart
    print_success "Server restarted."
}

update_server() {
    print_info "Updating StarRupture server..."
    print_warning "This will restart the server!"
    read -p "Continue? (y/N): " confirm
    if [[ $confirm == [yY] ]]; then
        docker-compose down
        docker-compose pull 2>/dev/null || true
        docker-compose build --no-cache
        docker-compose up -d
        print_success "Server updated and restarted."
    else
        print_info "Update cancelled."
    fi
}

show_logs() {
    print_info "Showing server logs (Ctrl+C to exit)..."
    docker-compose logs -f --tail=100
}

show_status() {
    print_header
    docker-compose ps
    echo ""
    print_info "Container stats:"
    docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}" $(docker-compose ps -q)
}

backup_server() {
    print_info "Creating backup..."
    mkdir -p "$BACKUP_DIR"
    BACKUP_FILE="$BACKUP_DIR/starrupture_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
    
    if [ -d "data/Saved" ]; then
        tar -czf "$BACKUP_FILE" data/Saved/
        print_success "Backup created: $BACKUP_FILE"
        
        # Show backup size
        SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        print_info "Backup size: $SIZE"
    else
        print_error "No data directory found. Server may not be initialized yet."
        exit 1
    fi
}

restore_backup() {
    print_warning "This will restore a backup and overwrite current saves!"
    ls -lh "$BACKUP_DIR"/*.tar.gz 2>/dev/null || {
        print_error "No backups found in $BACKUP_DIR"
        exit 1
    }
    
    echo ""
    read -p "Enter backup filename: " backup_file
    
    if [ -f "$BACKUP_DIR/$backup_file" ]; then
        print_info "Stopping server..."
        docker-compose stop
        
        print_info "Restoring backup..."
        tar -xzf "$BACKUP_DIR/$backup_file" -C data/
        
        print_success "Backup restored!"
        read -p "Start server now? (y/N): " confirm
        if [[ $confirm == [yY] ]]; then
            start_server
        fi
    else
        print_error "Backup file not found: $BACKUP_DIR/$backup_file"
        exit 1
    fi
}

console_access() {
    print_info "Accessing server container console..."
    print_warning "Type 'exit' to leave the console"
    docker-compose exec starrupture bash
}

show_ports() {
    print_header
    print_info "Configured ports:"
    echo ""
    grep -E "SERVER_PORT|QUERY_PORT" docker-compose.yml | sed 's/^/  /'
    echo ""
    print_info "Firewall status (UFW):"
    sudo ufw status | grep -E "7777|27015" || print_warning "UFW not active or ports not configured"
}

clean_logs() {
    print_warning "This will delete old log files!"
    read -p "Continue? (y/N): " confirm
    if [[ $confirm == [yY] ]]; then
        find logs/ -name "*.log" -mtime +7 -delete 2>/dev/null || true
        print_success "Old logs cleaned."
    else
        print_info "Clean cancelled."
    fi
}

rebuild() {
    print_info "Rebuilding Docker image..."
    docker-compose down
    docker-compose build --no-cache
    docker-compose up -d
    print_success "Image rebuilt and server started."
}

show_help() {
    print_header
    echo ""
    echo "Usage: ./manage.sh [command]"
    echo ""
    echo "Commands:"
    echo "  start       - Start the server"
    echo "  stop        - Stop the server"
    echo "  restart     - Restart the server"
    echo "  update      - Update server files and restart"
    echo "  logs        - Show server logs (follow mode)"
    echo "  status      - Show container status and stats"
    echo "  backup      - Create a backup of server data"
    echo "  restore     - Restore from a backup"
    echo "  console     - Access container console"
    echo "  ports       - Show port configuration"
    echo "  clean       - Clean old log files"
    echo "  rebuild     - Rebuild Docker image"
    echo "  help        - Show this help message"
    echo ""
    echo "Examples:"
    echo "  ./manage.sh start"
    echo "  ./manage.sh logs"
    echo "  ./manage.sh backup"
    echo ""
}

# Main script logic
case "${1:-help}" in
    start)
        start_server
        ;;
    stop)
        stop_server
        ;;
    restart)
        restart_server
        ;;
    update)
        update_server
        ;;
    logs)
        show_logs
        ;;
    status)
        show_status
        ;;
    backup)
        backup_server
        ;;
    restore)
        restore_backup
        ;;
    console)
        console_access
        ;;
    ports)
        show_ports
        ;;
    clean)
        clean_logs
        ;;
    rebuild)
        rebuild
        ;;
    help|*)
        show_help
        ;;
esac
