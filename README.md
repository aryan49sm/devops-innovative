# 🎙️ Research Paper to Podcast Generator

Transform research papers into engaging podcast conversations using microservices, Docker, and Kubernetes.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Local Development Setup](#local-development-setup)
- [EC2 Cloud Deployment](#ec2-cloud-deployment)
- [CI/CD Pipeline](#cicd-pipeline)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [DevSecOps](#devsecops)
- [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

This project demonstrates a complete **DevOps implementation** featuring:

- ✅ **Microservices Architecture** (2 services)
- ✅ **Containerization** with Docker
- ✅ **Orchestration** with Kubernetes (Minikube locally)
- ✅ **Infrastructure as Code** with shell scripts
- ✅ **CI/CD** with GitHub Actions
- ✅ **DevSecOps** practices (security scanning, code quality)
- ✅ **Cloud Deployment** on AWS EC2

---

## 🏗️ Architecture

### Microservices

1. **Frontend Service** (Port 5000)
   - Flask web application
   - PDF upload interface
   - Audio playback and download

2. **Backend Service** (Port 8000)
   - REST API for processing
   - PDF text extraction (PyPDF2)
   - Script generation (Google Gemini AI)
   - Audio generation (gTTS with multiple accents)
   - Audio merging (pydub)

### Deployment Environments

#### Local Development (Minikube + Kubernetes)
```
┌─────────────────────────────────┐
│    Minikube Kubernetes Cluster  │
│  ┌───────────┐   ┌───────────┐ │
│  │ Frontend  │   │  Backend  │ │
│  │   Pod     │──▶│    Pod    │ │
│  └───────────┘   └───────────┘ │
│       │                │         │
│  ┌────────┐      ┌─────────┐   │
│  │Service │      │ Service │   │
│  │NodePort│      │ClusterIP│   │
│  └────────┘      └─────────┘   │
└─────────────────────────────────┘
```

#### EC2 Production (Docker Compose)
```
┌─────────────────────────────────┐
│      AWS EC2 (t2.micro)         │
│  ┌───────────┐   ┌───────────┐ │
│  │ Frontend  │   │  Backend  │ │
│  │ Container │──▶│ Container │ │
│  └───────────┘   └───────────┘ │
│    Docker Compose Network       │
└─────────────────────────────────┘
```

---

## ✨ Features

- 📄 **PDF Processing**: Extracts text from research papers
- 🤖 **AI Script Generation**: Uses Google Gemini for natural conversations
- 🎭 **Multi-Speaker Audio**: Three distinct voices with different accents
  - Matthew (Host) - US English
  - Justin (Learner) - UK English
  - Joanna (Expert) - Australian English
- 🎵 **Audio Merging**: Combines segments into one podcast file
- 🌐 **Web Interface**: Simple, beautiful UI for interaction
- 🔄 **Real-time Processing**: Synchronous generation (2-3 minutes)

---

## 🛠️ Tech Stack

| Category | Technologies |
|----------|-------------|
| **Languages** | Python 3.11 |
| **Web Framework** | Flask |
| **Containerization** | Docker, Docker Compose |
| **Orchestration** | Kubernetes, Minikube |
| **Cloud** | AWS EC2 |
| **CI/CD** | GitHub Actions |
| **AI/ML** | Google Gemini AI |
| **TTS** | gTTS (Google Text-to-Speech) |
| **PDF Processing** | PyPDF2 |
| **Audio Processing** | pydub |
| **DevSecOps** | Gitleaks, Trivy, Pylint, Bandit, Black |

---

## 📦 Prerequisites

### For Local Development

1. **Docker Desktop**
   - Download: https://www.docker.com/products/docker-desktop
   - Ensure Docker daemon is running

2. **Minikube**
   - Install: https://minikube.sigs.k8s.io/docs/start/
   - Minimum: 2 CPUs, 4GB RAM

3. **kubectl**
   - Install: https://kubernetes.io/docs/tasks/tools/

4. **Python 3.11+** (for local testing)
   - Download: https://www.python.org/downloads/

5. **Google Gemini API Key**
   - Get free key: https://makersuite.google.com/app/apikey

### For EC2 Deployment

1. **AWS CLI**
   - Install: https://aws.amazon.com/cli/
   - Configure: `aws configure`

2. **AWS Account** with permissions to create:
   - EC2 instances
   - Security groups

3. **SSH Key Pair** for EC2 access

---

## 🚀 Local Development Setup

### Step 1: Clone Repository

```bash
git clone https://github.com/aryan49sm/research_paper_to_podcast_generation.git
cd research_paper_to_podcast_generation/devops-innovative
```

### Step 2: Set Up Python Virtual Environment

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows (CMD):
venv\Scripts\activate.bat

# On Windows (PowerShell):
venv\Scripts\Activate.ps1

# On Linux/Mac:
source venv/bin/activate
```

### Step 3: Install Dependencies (Optional - for local testing)

```bash
# Frontend dependencies
cd frontend-service
pip install -r requirements.txt
cd ..

# Backend dependencies
cd backend-service
pip install -r requirements.txt
cd ..
```

### Step 4: Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit .env and add your Gemini API key
# On Windows: notepad .env
# On Linux/Mac: nano .env
```

### Step 5: Deploy with Kubernetes (Minikube)

```bash
# Make script executable (Linux/Mac)
chmod +x scripts/setup-local.sh

# Run setup script
# On Windows (Git Bash): bash scripts/setup-local.sh
# On Linux/Mac: ./scripts/setup-local.sh
```

**What the script does:**
1. Checks prerequisites
2. Starts Minikube
3. Builds Docker images
4. Deploys to Kubernetes
5. Provides access URL

### Step 6: Access Application

```bash
# Get the service URL
minikube service frontend-service --url

# Open in browser: http://192.168.49.2:30000 (example)
```

### Step 7: Test the Application

1. Open the provided URL in your browser
2. Upload a PDF file (max 10MB)
3. Click "Generate Podcast"
4. Wait 2-3 minutes for processing
5. Listen or download the generated podcast

---

## ☁️ EC2 Cloud Deployment

### Step 1: Provision EC2 Instance

```bash
# Make sure AWS CLI is configured
aws configure

# Run provisioning script
bash scripts/provision-ec2.sh
```

This creates:
- t2.micro EC2 instance (free tier)
- Security group with ports 22, 80, 5000 open
- Installs Docker and Docker Compose

### Step 2: SSH into EC2

```bash
# Use the public IP from previous step
ssh -i your-key.pem ec2-user@<EC2-PUBLIC-IP>
```

### Step 3: Clone and Deploy

```bash
# Clone repository
git clone https://github.com/aryan49sm/research_paper_to_podcast_generation.git
cd research_paper_to_podcast_generation/devops-innovative

# Set up environment
cp .env.example .env
nano .env  # Add GEMINI_API_KEY

# Deploy with Docker Compose
bash scripts/deploy-ec2.sh
```

### Step 4: Access Application

```
http://<EC2-PUBLIC-IP>:5000
```

---

## 🔄 CI/CD Pipeline

The project includes a comprehensive GitHub Actions pipeline:

### Pipeline Stages

1. **Security Scanning** 🔒
   - Gitleaks: Detects secrets in code
   - Trivy: Scans for vulnerabilities

2. **Code Quality** 📝
   - Pylint: Python linting
   - Black: Code formatting check
   - Bandit: Security issue detection

3. **Build** 🐳
   - Builds Docker images for both services
   - Runs container security scans

4. **Test** 🧪
   - Runs unit tests (if available)
   - Generates coverage reports

5. **Push** 📤
   - Pushes images to Docker Hub (on main branch)

### Triggering the Pipeline

```bash
# Push to main branch
git add .
git commit -m "Your commit message"
git push origin main
```

### Required Secrets (for Docker Hub push)

Add these to your GitHub repository secrets:
- `DOCKER_USERNAME`: Your Docker Hub username
- `DOCKER_PASSWORD`: Your Docker Hub password/token

---

## 📚 Usage

### Using the Web Interface

1. **Upload PDF**
   - Click "Choose PDF File"
   - Select a research paper (max 10MB)
   - Click "Generate Podcast"

2. **Processing**
   - Wait 2-3 minutes while the system:
     - Extracts text from PDF
     - Generates engaging script with AI
     - Creates audio with multiple speakers
     - Merges audio segments

3. **Download/Listen**
   - Use the built-in audio player
   - Or download the MP3 file

### API Usage (Advanced)

```bash
# Direct API call to backend
curl -X POST http://localhost:8000/generate-podcast \
  -F "pdf=@your-paper.pdf" \
  --output podcast.mp3
```

---

## 📁 Project Structure

```
devops-innovative/
├── frontend-service/          # Frontend microservice
│   ├── app.py                 # Flask application
│   ├── templates/
│   │   └── index.html         # Web UI
│   ├── static/
│   │   ├── style.css          # Styles
│   │   └── script.js          # Frontend JS
│   ├── requirements.txt       # Dependencies
│   └── Dockerfile            # Container image
│
├── backend-service/           # Backend microservice
│   ├── app.py                 # Flask API
│   ├── processors/
│   │   ├── pdf_processor.py   # PDF extraction
│   │   ├── script_generator.py # AI script generation
│   │   └── audio_generator.py # TTS & merging
│   ├── requirements.txt       # Dependencies
│   └── Dockerfile            # Container image
│
├── k8s/                       # Kubernetes manifests
│   ├── configmap.yaml         # Configuration
│   ├── backend-deployment.yaml
│   ├── backend-service.yaml
│   ├── frontend-deployment.yaml
│   └── frontend-service.yaml
│
├── scripts/                   # Deployment scripts
│   ├── setup-local.sh         # Local Minikube setup
│   ├── provision-ec2.sh       # EC2 provisioning
│   └── deploy-ec2.sh          # EC2 deployment
│
├── .github/workflows/         # CI/CD
│   └── cicd-pipeline.yml      # GitHub Actions
│
├── docker-compose.yml         # Docker Compose (EC2)
├── .env.example               # Environment template
├── .gitignore
└── README.md
```

---

## 🔐 DevSecOps

### Security Practices Implemented

1. **Secrets Management**
   - Environment variables for API keys
   - Kubernetes Secrets
   - No hardcoded credentials

2. **Code Scanning**
   - Gitleaks: Prevents secret leaks
   - Bandit: Python security issues
   - Trivy: Container vulnerabilities

3. **Code Quality**
   - Pylint: Code standards
   - Black: Consistent formatting
   - Type hints and documentation

4. **Container Security**
   - Minimal base images (python:3.11-slim)
   - Non-root users
   - Health checks
   - Resource limits

---

## 🐛 Troubleshooting

### Common Issues

#### 1. Minikube won't start

```bash
# Delete and restart
minikube delete
minikube start --cpus=2 --memory=4096
```

#### 2. Pods not starting

```bash
# Check pod status
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

#### 3. "GEMINI_API_KEY not configured"

```bash
# Update the secret
kubectl delete secret app-secrets
kubectl create secret generic app-secrets \
  --from-literal=GEMINI_API_KEY='your-key-here'
kubectl rollout restart deployment/backend-deployment
```

#### 4. Docker build fails

```bash
# Clean Docker cache
docker system prune -a
```

#### 5. Port already in use

```bash
# On Windows, find and kill process
netstat -ano | findstr :5000
taskkill /PID <pid> /F

# On Linux/Mac
lsof -ti:5000 | xargs kill -9
```

### Logs and Debugging

```bash
# Kubernetes logs
kubectl logs -f deployment/frontend-deployment
kubectl logs -f deployment/backend-deployment

# Docker Compose logs
docker-compose logs -f
docker-compose logs -f backend
```

---

## 📊 Monitoring

### Kubernetes Dashboard

```bash
minikube dashboard
```

### Resource Usage

```bash
kubectl top pods
kubectl top nodes
```

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and linting
5. Submit a pull request

---

## 📝 License

This project is for educational purposes.

---

## 👥 Authors

- **Aryan** - [@aryan49sm](https://github.com/aryan49sm)

---

## 🙏 Acknowledgments

- Google Gemini AI for script generation
- gTTS for text-to-speech
- Flask community
- Kubernetes community

---

## 📞 Support

For issues and questions:
- GitHub Issues: [Create Issue](https://github.com/aryan49sm/research_paper_to_podcast_generation/issues)
- Documentation: This README

---

**Happy Podcasting! 🎙️🎉**
