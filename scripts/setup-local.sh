#!/bin/bash

################################################################################
# Local Development Setup Script - Minikube + Kubernetes
# For Windows, run with Git Bash or WSL
################################################################################

set -e  # Exit on error

echo "=================================="
echo "🚀 LOCAL SETUP - MINIKUBE + K8S"
echo "=================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "\n${YELLOW}Checking prerequisites...${NC}"

command -v minikube >/dev/null 2>&1 || {
    echo -e "${RED}❌ Minikube not found. Please install: https://minikube.sigs.k8s.io/docs/start/${NC}"
    exit 1
}

command -v kubectl >/dev/null 2>&1 || {
    echo -e "${RED}❌ kubectl not found. Please install: https://kubernetes.io/docs/tasks/tools/${NC}"
    exit 1
}

command -v docker >/dev/null 2>&1 || {
    echo -e "${RED}❌ Docker not found. Please install: https://docs.docker.com/get-docker/${NC}"
    exit 1
}

echo -e "${GREEN}✅ All prerequisites found${NC}"

# Start Minikube
echo -e "\n${YELLOW}Starting Minikube...${NC}"
minikube start --cpus=2 --memory=4096 --driver=docker

echo -e "${GREEN}✅ Minikube started${NC}"

# Configure Docker to use Minikube's Docker daemon
echo -e "\n${YELLOW}Configuring Docker environment...${NC}"
eval $(minikube -p minikube docker-env)

echo -e "${GREEN}✅ Docker environment configured${NC}"

# Build Docker images
echo -e "\n${YELLOW}Building Docker images...${NC}"

echo "  📦 Building backend-service..."
docker build -t backend-service:latest ./backend-service

echo "  📦 Building frontend-service..."
docker build -t frontend-service:latest ./frontend-service

echo -e "${GREEN}✅ Docker images built${NC}"

# Check if Gemini API key is set
echo -e "\n${YELLOW}Checking environment variables...${NC}"

if [ -z "$GEMINI_API_KEY" ]; then
    echo -e "${RED}⚠️  GEMINI_API_KEY not set!${NC}"
    echo "Please set your Gemini API key:"
    echo "  export GEMINI_API_KEY='your-api-key-here'"
    echo ""
    read -p "Enter your Gemini API key now (or press Enter to skip): " api_key
    if [ ! -z "$api_key" ]; then
        export GEMINI_API_KEY="$api_key"
        echo -e "${GREEN}✅ API key set${NC}"
    else:
        echo -e "${YELLOW}⚠️  Continuing without API key (script generation will fail)${NC}"
    fi
else
    echo -e "${GREEN}✅ GEMINI_API_KEY is set${NC}"
fi

# Update Kubernetes secret with API key
echo -e "\n${YELLOW}Creating Kubernetes resources...${NC}"

# Create temporary configmap with API key
cat > /tmp/k8s-secret.yaml <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: app-secrets
type: Opaque
stringData:
  GEMINI_API_KEY: "${GEMINI_API_KEY:-YOUR_API_KEY_HERE}"
EOF

# Apply Kubernetes manifests
kubectl apply -f k8s/configmap.yaml
kubectl apply -f /tmp/k8s-secret.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/backend-service.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl apply -f k8s/frontend-service.yaml

rm /tmp/k8s-secret.yaml

echo -e "${GREEN}✅ Kubernetes resources created${NC}"

# Wait for pods to be ready
echo -e "\n${YELLOW}Waiting for pods to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app=backend --timeout=120s
kubectl wait --for=condition=ready pod -l app=frontend --timeout=120s

echo -e "${GREEN}✅ All pods are ready${NC}"

# Get service URL
echo -e "\n${YELLOW}Getting service URL...${NC}"
SERVICE_URL=$(minikube service frontend-service --url)

echo -e "\n${GREEN}=================================="
echo "✅ DEPLOYMENT SUCCESSFUL!"
echo "==================================${NC}"
echo ""
echo "🌐 Access the application at:"
echo "   ${SERVICE_URL}"
echo ""
echo "📊 Useful commands:"
echo "   kubectl get pods                 # Check pod status"
echo "   kubectl get services             # Check services"
echo "   kubectl logs -f <pod-name>       # View logs"
echo "   minikube dashboard               # Open Kubernetes dashboard"
echo "   minikube service frontend-service  # Get frontend URL"
echo ""
echo "🛑 To stop:"
echo "   kubectl delete -f k8s/           # Delete all resources"
echo "   minikube stop                    # Stop Minikube"
echo ""
