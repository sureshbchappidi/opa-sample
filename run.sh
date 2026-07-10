#!/bin/bash

# OPA Learning Application - Run Script
# This script starts the OPA server and runs the authorization tests

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_NAME="OPA Sample"
ENV_FILE="$SCRIPT_DIR/.env"

# Load .env values when present so image version is configurable in one place.
if [ -f "$ENV_FILE" ]; then
    set -a
    source "$ENV_FILE"
    set +a
fi

OPA_IMAGE="${OPA_IMAGE:-openpolicyagent/opa:1.18.2}"

echo "================================================"
echo "OPA Learning Application - Starting"
echo "================================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    echo "Please install Docker from: https://www.docker.com/products/docker-desktop"
    exit 1
fi

# Check if Docker daemon is running
if ! docker info &> /dev/null; then
    echo -e "${RED}✗ Docker daemon is not running${NC}"
    echo "Please start Docker Desktop or Docker daemon"
    exit 1
fi

echo -e "${GREEN}✓ Docker is installed and running${NC}"
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}✗ Python 3 is not installed${NC}"
    echo "Please install Python 3 from: https://www.python.org/downloads/"
    exit 1
fi

echo -e "${GREEN}✓ Python 3 is installed${NC}"
echo ""

# Set up Python virtual environment if it doesn't exist
if [ ! -d "$SCRIPT_DIR/.venv" ]; then
    echo "Setting up Python virtual environment..."
    python3 -m venv "$SCRIPT_DIR/.venv"
    echo -e "${GREEN}✓ Virtual environment created${NC}"
    echo ""
fi

# Activate virtual environment
source "$SCRIPT_DIR/.venv/bin/activate"
echo -e "${GREEN}✓ Virtual environment activated${NC}"

# Install/upgrade required packages
echo "Installing Python dependencies..."
pip install -q requests
echo -e "${GREEN}✓ Dependencies installed${NC}"
echo ""

# Check if port 8181 is in use
if netstat -tuln 2>/dev/null | grep -q ":8181 "; then
    echo -e "${YELLOW}⚠ Port 8181 is already in use${NC}"
    echo "Checking if it's an OPA container..."
    if docker ps | grep -q "opa"; then
        echo -e "${GREEN}✓ OPA container is already running${NC}"
    else
        echo -e "${RED}✗ Port 8181 is occupied by another process${NC}"
        echo "Please free up port 8181 or stop the conflicting process"
        exit 1
    fi
else
    echo "Starting OPA server..."
    # Remove any existing OPA containers
    docker rm -f opa 2>/dev/null || true
    
    # Start OPA with the policy file mounted
    docker run -d \
        --name opa \
        -p 8181:8181 \
        -v "$SCRIPT_DIR:/policies" \
        "$OPA_IMAGE" \
        run --server --addr 0.0.0.0:8181 /policies/authz.rego
    
    # Wait for OPA to start
    sleep 2
    
    # Check if OPA is healthy
    if curl -s http://localhost:8181/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OPA server started successfully${NC}"
    else
        echo -e "${RED}✗ OPA server failed to start${NC}"
        echo "Docker logs:"
        docker logs opa
        exit 1
    fi
fi

echo ""
echo "================================================"
echo "Running Authorization Tests"
echo "================================================"
echo ""

# Run the Python application
python3 "$SCRIPT_DIR/app.py"

echo ""
echo "================================================"
echo -e "${GREEN}✓ Tests completed successfully!${NC}"
echo "================================================"
echo ""
echo "To clean up OPA container, run:"
echo "  docker rm -f opa"
echo ""
