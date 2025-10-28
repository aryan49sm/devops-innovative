# 🚀 Quick Start Guide - Windows Setup

## Prerequisites Installation (Windows)

### 1. Install Docker Desktop

1. Download: https://www.docker.com/products/docker-desktop
2. Install and restart computer
3. Open Docker Desktop and ensure it's running (whale icon in system tray)

### 2. Install Minikube

```cmd
# Using Chocolatey (recommended)
choco install minikube

# OR download installer from:
# https://minikube.sigs.k8s.io/docs/start/
```

### 3. Install kubectl

```cmd
# Using Chocolatey
choco install kubernetes-cli

# Verify installation
kubectl version --client
```

### 4. Install Git Bash (for running shell scripts)

Download: https://git-scm.com/download/win

---

## 🎯 Local Setup (Windows)

### Step 1: Clone Repository

```cmd
cd D:\Projects
git clone https://github.com/aryan49sm/research_paper_to_podcast_generation.git
cd research_paper_to_podcast_generation\devops-innovative
```

### Step 2: Create Virtual Environment

```cmd
:: Create venv
python -m venv venv

:: Activate venv (CMD)
venv\Scripts\activate.bat

:: Activate venv (PowerShell)
venv\Scripts\Activate.ps1
```

### Step 3: Set Environment Variables

```cmd
:: Copy template
copy .env.example .env

:: Edit with notepad
notepad .env

:: Add your Gemini API key:
:: GEMINI_API_KEY=your_actual_key_here
```

### Step 4: Start Minikube

```cmd
:: Start Minikube with Docker driver
minikube start --cpus=2 --memory=4096 --driver=docker

:: Wait for it to start (1-2 minutes)
minikube status
```

### Step 5: Build Docker Images

```cmd
:: Configure Docker to use Minikube's Docker daemon
@FOR /f "tokens=*" %i IN ('minikube -p minikube docker-env --shell cmd') DO @%i

:: Build backend image
cd backend-service
docker build -t backend-service:latest .
cd ..

:: Build frontend image
cd frontend-service
docker build -t frontend-service:latest .
cd ..

:: Verify images
docker images | findstr service
```

### Step 6: Deploy to Kubernetes

```cmd
:: Update secret with your API key
kubectl create secret generic app-secrets --from-literal=GEMINI_API_KEY=your_key_here

:: Apply Kubernetes manifests
kubectl apply -f k8s\configmap.yaml
kubectl apply -f k8s\backend-deployment.yaml
kubectl apply -f k8s\backend-service.yaml
kubectl apply -f k8s\frontend-deployment.yaml
kubectl apply -f k8s\frontend-service.yaml

:: Wait for pods to be ready
kubectl get pods -w
:: Press Ctrl+C when both pods show 1/1 READY
```

### Step 7: Access Application

```cmd
:: Get service URL
minikube service frontend-service --url

:: Open the URL in your browser
:: Example: http://192.168.49.2:30000
```

---

## 🐛 Troubleshooting (Windows)

### Issue 1: Docker not found

**Solution:**
```cmd
:: Ensure Docker Desktop is running
:: Check system tray for Docker whale icon
:: If not running, start Docker Desktop application
```

### Issue 2: Minikube start fails

**Solution:**
```cmd
:: Delete existing cluster
minikube delete

:: Start fresh
minikube start --cpus=2 --memory=4096 --driver=docker
```

### Issue 3: kubectl command not found

**Solution:**
```cmd
:: Verify installation
where kubectl

:: If not found, restart CMD/PowerShell after installation
```

### Issue 4: Port 30000 not accessible

**Solution:**
```cmd
:: Check if pods are running
kubectl get pods

:: Check if service is created
kubectl get services

:: Use port-forward as alternative
kubectl port-forward service/frontend-service 5000:5000

:: Then access: http://localhost:5000
```

### Issue 5: "Cannot connect to backend"

**Solution:**
```cmd
:: Check backend logs
kubectl logs deployment/backend-deployment

:: Check if backend service is up
kubectl get endpoints backend-service

:: Restart deployments
kubectl rollout restart deployment/backend-deployment
kubectl rollout restart deployment/frontend-deployment
```

---

## 📝 Useful Commands (Windows)

```cmd
:: Check Minikube status
minikube status

:: View Kubernetes dashboard
minikube dashboard

:: Check pods
kubectl get pods

:: View logs
kubectl logs -f deployment/frontend-deployment
kubectl logs -f deployment/backend-deployment

:: Describe pod (for debugging)
kubectl describe pod <pod-name>

:: Delete all resources
kubectl delete -f k8s\

:: Stop Minikube
minikube stop

:: Delete Minikube cluster
minikube delete
```

---

## 🔄 Making Changes and Redeploying

```cmd
:: 1. Make your code changes

:: 2. Rebuild Docker images
@FOR /f "tokens=*" %i IN ('minikube -p minikube docker-env --shell cmd') DO @%i
docker build -t backend-service:latest backend-service\
docker build -t frontend-service:latest frontend-service\

:: 3. Restart deployments
kubectl rollout restart deployment/backend-deployment
kubectl rollout restart deployment/frontend-deployment

:: 4. Wait for new pods
kubectl get pods -w
```

---

## 🎉 Success Checklist

- [ ] Docker Desktop installed and running
- [ ] Minikube installed and started
- [ ] kubectl installed
- [ ] Virtual environment created and activated
- [ ] .env file created with GEMINI_API_KEY
- [ ] Docker images built successfully
- [ ] Kubernetes resources deployed
- [ ] Pods are running (kubectl get pods shows 1/1)
- [ ] Frontend accessible in browser
- [ ] Can upload PDF and generate podcast

---

## 📞 Need Help?

If you're stuck:

1. Check error messages carefully
2. Review logs: `kubectl logs <pod-name>`
3. Ensure all prerequisites are installed
4. Try restarting Minikube: `minikube delete && minikube start`
5. Check Docker Desktop is running

---

**Ready to generate podcasts! 🎙️**
