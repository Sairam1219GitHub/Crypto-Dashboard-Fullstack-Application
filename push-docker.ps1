# PowerShell script to build and push Docker images to Docker Hub
# Usage: .\push-docker.ps1 -DockerUsername <your-dockerhub-username>

param(
    [Parameter(Mandatory=$true)]
    [string]$DockerUsername,
    
    [Parameter(Mandatory=$false)]
    [string]$Version = "latest"
)

Write-Host "🐳 Building and pushing Docker images for user: $DockerUsername" -ForegroundColor Cyan
Write-Host ""

# Build backend image
Write-Host "📦 Building backend image..." -ForegroundColor Yellow
docker build -t "${DockerUsername}/crypto-dashboard-backend:latest" ./backend

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to build backend image" -ForegroundColor Red
    exit 1
}

# Build frontend image
Write-Host "📦 Building frontend image..." -ForegroundColor Yellow
docker build -t "${DockerUsername}/crypto-dashboard-frontend:latest" `
    --build-arg REACT_APP_API_URL=http://localhost:5000/api `
    ./frontend

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to build frontend image" -ForegroundColor Red
    exit 1
}

# Tag images with version
if ($Version -ne "latest") {
    docker tag "${DockerUsername}/crypto-dashboard-backend:latest" "${DockerUsername}/crypto-dashboard-backend:${Version}"
    docker tag "${DockerUsername}/crypto-dashboard-frontend:latest" "${DockerUsername}/crypto-dashboard-frontend:${Version}"
}

# Login to Docker Hub
Write-Host ""
Write-Host "🔐 Logging in to Docker Hub..." -ForegroundColor Yellow
docker login

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to login to Docker Hub" -ForegroundColor Red
    exit 1
}

# Push images
Write-Host ""
Write-Host "📤 Pushing backend image..." -ForegroundColor Yellow
docker push "${DockerUsername}/crypto-dashboard-backend:latest"
if ($Version -ne "latest") {
    docker push "${DockerUsername}/crypto-dashboard-backend:${Version}"
}

Write-Host "📤 Pushing frontend image..." -ForegroundColor Yellow
docker push "${DockerUsername}/crypto-dashboard-frontend:latest"
if ($Version -ne "latest") {
    docker push "${DockerUsername}/crypto-dashboard-frontend:${Version}"
}

Write-Host ""
Write-Host "✅ Successfully pushed images to Docker Hub!" -ForegroundColor Green
Write-Host ""
Write-Host "Images pushed:" -ForegroundColor Cyan
Write-Host "  - ${DockerUsername}/crypto-dashboard-backend:latest"
if ($Version -ne "latest") {
    Write-Host "  - ${DockerUsername}/crypto-dashboard-backend:${Version}"
}
Write-Host "  - ${DockerUsername}/crypto-dashboard-frontend:latest"
if ($Version -ne "latest") {
    Write-Host "  - ${DockerUsername}/crypto-dashboard-frontend:${Version}"
}
Write-Host ""
Write-Host "To use these images, update docker-compose.yml with your image names." -ForegroundColor Yellow


