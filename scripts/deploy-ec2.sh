#!/bin/bash

################################################################################
# EC2 Deployment Script - Docker Compose
# Deploys application on EC2 using Docker Compose
################################################################################

set -e

echo "=================================="
echo "🚀 EC2 DEPLOYMENT - DOCKER COMPOSE"
echo "=================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Check if .env file exists
echo -e "\n${YELLOW}Checking environment variables...${NC}"

if [ ! -f .env ]; then
    echo -e "${YELLOW}⚠️  .env file not found. Creating from template...${NC}"
    cp .env.example .env
    echo -e "${RED}❌ Please edit .env file and add your GEMINI_API_KEY${NC}"
    exit 1
fi

# Source .env
export $(cat .env | xargs)

if [ -z "$GEMINI_API_KEY" ]; then
    echo -e "${RED}❌ GEMINI_API_KEY not set in .env file${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Environment variables loaded${NC}"

# Stop existing containers
echo -e "\n${YELLOW}Stopping existing containers...${NC}"
docker-compose down 2>/dev/null || echo "No existing containers"

# Build and start services
echo -e "\n${YELLOW}Building Docker images...${NC}"
docker-compose build

echo -e "\n${YELLOW}Starting services...${NC}"
docker-compose up -d

# Wait for services to be healthy
echo -e "\n${YELLOW}Waiting for services to be ready...${NC}"
sleep 10

# Check service health
BACKEND_HEALTH=$(curl -s http://localhost:8000/health || echo "failed")
FRONTEND_HEALTH=$(curl -s http://localhost:5000/health || echo "failed")

if [[ $BACKEND_HEALTH == *"healthy"* ]] && [[ $FRONTEND_HEALTH == *"healthy"* ]]; then
    echo -e "${GREEN}✅ All services are healthy${NC}"
else
    echo -e "${RED}⚠️  Some services may not be ready yet${NC}"
fi

echo -e "\n${GREEN}=================================="
echo "✅ DEPLOYMENT SUCCESSFUL!"
echo "==================================${NC}"
echo ""
echo "🌐 Access the application at:"
echo "   http://$(curl -s ifconfig.me):5000"
echo "   or"
echo "   http://localhost:5000 (if accessing from EC2)"
echo ""
echo "📊 Useful commands:"
echo "   docker-compose ps                # Check container status"
echo "   docker-compose logs -f           # View logs"
echo "   docker-compose logs -f backend   # View backend logs"
echo "   docker-compose logs -f frontend  # View frontend logs"
echo "   docker-compose down              # Stop all services"
echo "   docker-compose restart           # Restart services"
echo ""
