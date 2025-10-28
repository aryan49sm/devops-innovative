@echo off
REM ============================================================================
REM Windows Setup Script for Local Development (Minikube + Kubernetes)
REM ============================================================================

echo ============================================
echo 🚀 WINDOWS LOCAL SETUP - MINIKUBE + K8S
echo ============================================
echo.

REM Check if running in correct directory
if not exist "frontend-service" (
    echo ❌ Error: Please run this script from the devops-innovative directory
    echo    Current directory: %CD%
    pause
    exit /b 1
)

REM Check Docker
echo 📋 Checking prerequisites...
docker version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker not found. Please install Docker Desktop.
    echo    Download: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)
echo ✅ Docker found

REM Check Minikube
minikube version >nul 2>&1
if errorlevel 1 (
    echo ❌ Minikube not found. Please install Minikube.
    echo    Download: https://minikube.sigs.k8s.io/docs/start/
    pause
    exit /b 1
)
echo ✅ Minikube found

REM Check kubectl
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl not found. Please install kubectl.
    pause
    exit /b 1
)
echo ✅ kubectl found

echo.
echo ============================================
echo 📦 Starting Minikube...
echo ============================================
minikube start --cpus=2 --memory=4096 --driver=docker
if errorlevel 1 (
    echo ❌ Failed to start Minikube
    pause
    exit /b 1
)
echo ✅ Minikube started

echo.
echo ============================================
echo 🔧 Configuring Docker environment...
echo ============================================
@FOR /f "tokens=*" %%i IN ('minikube -p minikube docker-env --shell cmd') DO @%%i
echo ✅ Docker environment configured

echo.
echo ============================================
echo 🐳 Building Docker images...
echo ============================================

echo Building backend-service...
docker build -t backend-service:latest backend-service
if errorlevel 1 (
    echo ❌ Failed to build backend image
    pause
    exit /b 1
)

echo Building frontend-service...
docker build -t frontend-service:latest frontend-service
if errorlevel 1 (
    echo ❌ Failed to build frontend image
    pause
    exit /b 1
)

echo ✅ Docker images built

echo.
echo ============================================
echo 🔑 Setting up Gemini API Key...
echo ============================================

REM Check if .env exists
if not exist ".env" (
    echo Creating .env file from template...
    copy .env.example .env >nul
    echo.
    echo ⚠️  Please edit .env file and add your GEMINI_API_KEY
    echo.
    notepad .env
    pause
)

REM Read API key from .env
for /f "tokens=1,2 delims==" %%a in ('findstr "GEMINI_API_KEY" .env') do set GEMINI_API_KEY=%%b

if "%GEMINI_API_KEY%"=="your_gemini_api_key_here" (
    echo ❌ Please set a valid GEMINI_API_KEY in .env file
    notepad .env
    pause
    exit /b 1
)

if "%GEMINI_API_KEY%"=="" (
    echo ❌ GEMINI_API_KEY not found in .env file
    pause
    exit /b 1
)

echo ✅ GEMINI_API_KEY found

echo.
echo ============================================
echo ☸️  Deploying to Kubernetes...
echo ============================================

REM Delete existing secret if it exists
kubectl delete secret app-secrets >nul 2>&1

REM Create secret with API key
kubectl create secret generic app-secrets --from-literal=GEMINI_API_KEY=%GEMINI_API_KEY%
if errorlevel 1 (
    echo ❌ Failed to create secret
    pause
    exit /b 1
)

REM Apply Kubernetes manifests
echo Applying ConfigMap...
kubectl apply -f k8s\configmap.yaml

echo Applying Backend deployment...
kubectl apply -f k8s\backend-deployment.yaml

echo Applying Backend service...
kubectl apply -f k8s\backend-service.yaml

echo Applying Frontend deployment...
kubectl apply -f k8s\frontend-deployment.yaml

echo Applying Frontend service...
kubectl apply -f k8s\frontend-service.yaml

echo ✅ Kubernetes resources deployed

echo.
echo ============================================
echo ⏳ Waiting for pods to be ready...
echo ============================================
timeout /t 10 >nul

:wait_loop
kubectl get pods | findstr "Running" >nul
if errorlevel 1 (
    echo Pods not ready yet, waiting...
    timeout /t 5 >nul
    goto wait_loop
)

echo ✅ Pods are running

echo.
echo ============================================
echo 🎉 DEPLOYMENT SUCCESSFUL!
echo ============================================
echo.

REM Get service URL
for /f "tokens=*" %%i in ('minikube service frontend-service --url') do set SERVICE_URL=%%i

echo 🌐 Access your application at:
echo    %SERVICE_URL%
echo.
echo 📊 Useful commands:
echo    kubectl get pods                 - Check pod status
echo    kubectl get services             - Check services
echo    kubectl logs -f ^<pod-name^>     - View logs
echo    minikube dashboard               - Open dashboard
echo.
echo 🛑 To stop:
echo    kubectl delete -f k8s\           - Delete resources
echo    minikube stop                    - Stop Minikube
echo.

REM Open browser automatically
echo Opening browser...
timeout /t 3 >nul
start %SERVICE_URL%

pause
