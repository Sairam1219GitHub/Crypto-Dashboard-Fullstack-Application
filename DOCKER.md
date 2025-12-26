# Docker Setup Guide

This guide explains how to build and run the Crypto Dashboard using Docker and Docker Compose.

## Prerequisites

- **Docker** (v20.10 or higher) - [Download](https://www.docker.com/get-started)
- **Docker Compose** (v2.0 or higher) - Usually comes with Docker Desktop

## Quick Start

### 1. Build and Run with Docker Compose

From the `Crypto_Dashboard` directory:

```bash
docker-compose up --build
```

This will:
- Build both backend and frontend Docker images
- Start both containers
- Set up networking between services

### 2. Access the Application

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000/api
- **Health Check**: http://localhost:5000/api/health

## Docker Commands

### Build and Start Services

```bash
# Build and start in detached mode
docker-compose up -d --build

# View logs
docker-compose logs -f

# View logs for specific service
docker-compose logs -f backend
docker-compose logs -f frontend
```

### Stop Services

```bash
# Stop services
docker-compose stop

# Stop and remove containers
docker-compose down

# Stop, remove containers, and remove volumes
docker-compose down -v
```

### Rebuild After Code Changes

```bash
# Rebuild and restart
docker-compose up --build -d

# Rebuild specific service
docker-compose build frontend
docker-compose up -d frontend
```

### Check Service Status

```bash
# List running containers
docker-compose ps

# Check service health
docker-compose ps
```

## Individual Docker Builds

### Build Backend Only

```bash
cd backend
docker build -t crypto-dashboard-backend .
docker run -p 5000:5000 crypto-dashboard-backend
```

### Build Frontend Only

```bash
cd frontend
docker build -t crypto-dashboard-frontend --build-arg REACT_APP_API_URL=http://localhost:5000/api .
docker run -p 3000:80 crypto-dashboard-frontend
```

## Environment Variables

### Backend Environment Variables

Create a `.env` file in the `backend` directory (optional):

```env
PORT=5000
NODE_ENV=production
```

### Frontend Environment Variables

The frontend API URL is set during build time via Docker build args. To change it:

1. Edit `docker-compose.yml`:
```yaml
frontend:
  build:
    args:
      - REACT_APP_API_URL=http://your-backend-url/api
```

2. Rebuild:
```bash
docker-compose build frontend
docker-compose up -d frontend
```

## Troubleshooting

### Port Already in Use

If ports 3000 or 5000 are already in use, modify `docker-compose.yml`:

```yaml
services:
  backend:
    ports:
      - "5001:5000"  # Change host port
  frontend:
    ports:
      - "3001:80"    # Change host port
```

### Container Won't Start

1. Check logs:
```bash
docker-compose logs backend
docker-compose logs frontend
```

2. Check if containers are running:
```bash
docker-compose ps
```

3. Restart services:
```bash
docker-compose restart
```

### Frontend Can't Connect to Backend

1. Ensure backend is healthy:
```bash
curl http://localhost:5000/api/health
```

2. Check network connectivity:
```bash
docker-compose exec frontend ping backend
```

3. Verify API URL in frontend build:
```bash
docker-compose exec frontend env | grep REACT_APP_API_URL
```

### Clear Everything and Start Fresh

```bash
# Stop and remove everything
docker-compose down -v

# Remove images
docker rmi crypto-dashboard-backend crypto-dashboard-frontend

# Rebuild from scratch
docker-compose up --build
```

## Production Deployment

For production deployment:

1. **Update API URL**: Set `REACT_APP_API_URL` to your production backend URL
2. **Use Environment Variables**: Create `.env` files for each service
3. **Enable HTTPS**: Configure nginx with SSL certificates
4. **Resource Limits**: Add resource limits in `docker-compose.yml`:

```yaml
services:
  backend:
    deploy:
      resources:
        limits:
          cpus: '1'
          memory: 512M
  frontend:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 256M
```

## Docker Images

### Image Sizes

- **Backend**: ~150MB (Node.js Alpine)
- **Frontend**: ~50MB (Nginx Alpine with built React app)

### Pushing to Docker Registry

To push images to Docker Hub or another registry:

```bash
# Tag images
docker tag crypto-dashboard-backend yourusername/crypto-dashboard-backend:latest
docker tag crypto-dashboard-frontend yourusername/crypto-dashboard-frontend:latest

# Login to registry
docker login

# Push images
docker push yourusername/crypto-dashboard-backend:latest
docker push yourusername/crypto-dashboard-frontend:latest
```

## Health Checks

Both services include health checks:

- **Backend**: `/api/health` endpoint
- **Frontend**: Nginx health endpoint at `/health`

Check health status:
```bash
docker-compose ps
```

## Network Configuration

Services communicate via the `crypto-network` bridge network. The frontend connects to the backend using the service name `backend` within the Docker network, but uses `localhost:5000` when accessed from the browser.

## Additional Notes

- **Caching**: The backend implements 60-second caching to minimize API calls
- **Auto-restart**: Services are configured to restart unless stopped
- **Logs**: All logs are available via `docker-compose logs`
- **Volumes**: No persistent volumes are required (stateless services)

For more information, see the main [README.md](./README.md).


