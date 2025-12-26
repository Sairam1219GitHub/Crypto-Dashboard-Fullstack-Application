#!/bin/bash

# Script to build and push Docker images to Docker Hub
# Usage: ./push-docker.sh <your-dockerhub-username>

set -e

DOCKER_USERNAME=${1:-""}

if [ -z "$DOCKER_USERNAME" ]; then
    echo "Usage: ./push-docker.sh <your-dockerhub-username>"
    echo "Example: ./push-docker.sh johndoe"
    exit 1
fi

echo "🐳 Building and pushing Docker images for user: $DOCKER_USERNAME"
echo ""

# Build backend image
echo "📦 Building backend image..."
docker build -t ${DOCKER_USERNAME}/crypto-dashboard-backend:latest ./backend

# Build frontend image
echo "📦 Building frontend image..."
docker build -t ${DOCKER_USERNAME}/crypto-dashboard-frontend:latest \
    --build-arg REACT_APP_API_URL=http://localhost:5000/api \
    ./frontend

# Tag images with version
VERSION=${VERSION:-"latest"}
docker tag ${DOCKER_USERNAME}/crypto-dashboard-backend:latest ${DOCKER_USERNAME}/crypto-dashboard-backend:${VERSION}
docker tag ${DOCKER_USERNAME}/crypto-dashboard-frontend:latest ${DOCKER_USERNAME}/crypto-dashboard-frontend:${VERSION}

# Login to Docker Hub
echo ""
echo "🔐 Logging in to Docker Hub..."
docker login

# Push images
echo ""
echo "📤 Pushing backend image..."
docker push ${DOCKER_USERNAME}/crypto-dashboard-backend:latest
docker push ${DOCKER_USERNAME}/crypto-dashboard-backend:${VERSION}

echo "📤 Pushing frontend image..."
docker push ${DOCKER_USERNAME}/crypto-dashboard-frontend:latest
docker push ${DOCKER_USERNAME}/crypto-dashboard-frontend:${VERSION}

echo ""
echo "✅ Successfully pushed images to Docker Hub!"
echo ""
echo "Images pushed:"
echo "  - ${DOCKER_USERNAME}/crypto-dashboard-backend:latest"
echo "  - ${DOCKER_USERNAME}/crypto-dashboard-backend:${VERSION}"
echo "  - ${DOCKER_USERNAME}/crypto-dashboard-frontend:latest"
echo "  - ${DOCKER_USERNAME}/crypto-dashboard-frontend:${VERSION}"
echo ""
echo "To use these images, update docker-compose.yml with your image names."


