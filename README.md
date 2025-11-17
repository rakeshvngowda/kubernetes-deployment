# Sample Node.js Application - Kubernetes Deployment Guide

A simple Node.js Express application deployed on Minikube with Kubernetes.

## 📋 Table of Contents

- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Local Development](#local-development)
- [Docker Setup](#docker-setup)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Updating and Redeploying](#updating-and-redeploying)
- [LoadBalancer Configuration](#loadbalancer-configuration)
- [Useful Commands](#useful-commands)
- [Troubleshooting](#troubleshooting)

## 🔧 Prerequisites

- Node.js (v18 or higher)
- Docker
- Minikube
- kubectl

### Installation

```bash
# Install Node.js
# Visit: https://nodejs.org/

# Install Docker
# Visit: https://docs.docker.com/get-docker/

# Install Minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

## 📁 Project Structure

```
sample-nodejs-project/
├── server.js              # Main application file
├── package.json           # Node.js dependencies
├── Dockerfile            # Docker configuration
├── deploy.sh             # Deployment automation script
├── k8/
│   ├── deployment.yaml   # Kubernetes Deployment
│   └── service.yaml      # Kubernetes Service (LoadBalancer)
└── README.md            # This file
```

## 💻 Local Development

### 1. Install Dependencies

```bash
npm install
```

### 2. Run Locally

```bash
npm start
```

The application will be available at `http://localhost:3000`

## 🐳 Docker Setup

### Build Docker Image

```bash
docker build -t sample-nodejs-app:latest .
```

### Run Docker Container

```bash
docker run -p 3000:3000 sample-nodejs-app:latest
```

### Run in Detached Mode

```bash
docker run -d -p 3000:3000 --name nodejs-container sample-nodejs-app:latest
```

### Stop and Remove Container

```bash
docker stop nodejs-container
docker rm nodejs-container
```

## ☸️ Kubernetes Deployment

### 1. Start Minikube

```bash
minikube start
```

### 2. Configure Docker Environment

```bash
eval $(minikube docker-env)
```

**Note:** Run this in every new terminal session before building images.

### 3. Build Docker Image in Minikube

```bash
docker build -t sample-nodejs-app:v1 .
```

### 4. Verify Image

```bash
docker images | grep sample-nodejs-app
```

### 5. Deploy to Kubernetes

```bash
# Apply deployment
kubectl apply -f k8/deployment.yaml

# Apply service
kubectl apply -f k8/service.yaml
```

### 6. Verify Deployment

```bash
# Check deployments
kubectl get deployments

# Check pods
kubectl get pods

# Check services
kubectl get services
```

### 7. Access the Application

#### Option A: Using Minikube Service

```bash
minikube service sample-nodejs-service
```

#### Option B: Using Minikube Tunnel (LoadBalancer)

In a separate terminal, run:
```bash
minikube tunnel
```

Then get the external IP:
```bash
kubectl get svc sample-nodejs-service
```

Access via: `http://<EXTERNAL-IP>`

## 🔄 Updating and Redeploying

### Method 1: Using Deployment Script (Recommended)

```bash
# Make your code changes in server.js

# Run deployment script with new version
chmod +x deploy.sh
./deploy.sh v2
```

### Method 2: Manual Update

```bash
# 1. Make code changes
# Edit server.js

# 2. Switch to Minikube Docker environment
eval $(minikube docker-env)

# 3. Build new image version
docker build -t sample-nodejs-app:v2 .

# 4. Update deployment
kubectl set image deployment/sample-nodejs-deployment sample-nodejs-container=sample-nodejs-app:v2

# 5. Watch rollout
kubectl rollout status deployment/sample-nodejs-deployment
```

### Method 3: Force Restart (Same Version)

```bash
# Rebuild image
eval $(minikube docker-env)
docker build -t sample-nodejs-app:latest .

# Restart deployment
kubectl rollout restart deployment/sample-nodejs-deployment
```

## 🌐 LoadBalancer Configuration

### Option 1: Using Minikube Tunnel

**Terminal 1:**
```bash
minikube tunnel
```

Keep this running!

**Terminal 2:**
```bash
kubectl apply -f k8/service.yaml
kubectl get svc sample-nodejs-service
```

### Option 2: Using MetalLB

```bash
# Enable MetalLB addon
minikube addons enable metallb

# Configure IP range
minikube addons configure metallb
# Enter IP range when prompted (e.g., 192.168.49.100 - 192.168.49.110)

# Apply service
kubectl apply -f k8/service.yaml

# Get external IP
kubectl get svc sample-nodejs-service
```

## 🛠️ Useful Commands

### Minikube Commands

```bash
# Start Minikube
minikube start

# Stop Minikube
minikube stop

# Delete Minikube cluster
minikube delete

# Check Minikube status
minikube status

# Get Minikube IP
minikube ip

# SSH into Minikube
minikube ssh

# View Minikube dashboard
minikube dashboard
```

### Kubectl Commands

```bash
# Get all resources
kubectl get all

# Get pods with watch
kubectl get pods -w

# Describe a pod
kubectl describe pod <pod-name>

# View pod logs
kubectl logs <pod-name>

# Follow pod logs
kubectl logs -f <pod-name>

# Execute command in pod
kubectl exec -it <pod-name> -- /bin/sh

# Delete deployment
kubectl delete deployment sample-nodejs-deployment

# Delete service
kubectl delete service sample-nodejs-service

# View deployment details
kubectl describe deployment sample-nodejs-deployment

# Scale deployment
kubectl scale deployment sample-nodejs-deployment --replicas=5
```

### Rollout Commands

```bash
# View rollout status
kubectl rollout status deployment/sample-nodejs-deployment

# View rollout history
kubectl rollout history deployment/sample-nodejs-deployment

# Undo rollout (rollback)
kubectl rollout undo deployment/sample-nodejs-deployment

# Rollback to specific revision
kubectl rollout undo deployment/sample-nodejs-deployment --to-revision=2

# Pause rollout
kubectl rollout pause deployment/sample-nodejs-deployment

# Resume rollout
kubectl rollout resume deployment/sample-nodejs-deployment
```

### Docker Commands

```bash
# List running containers
docker ps

# List all containers
docker ps -a

# List images
docker images

# Remove image
docker rmi sample-nodejs-app:v1

# Remove all unused images
docker image prune -a

# View container logs
docker logs <container-id>

# Stop container
docker stop <container-id>

# Remove container
docker rm <container-id>
```

## 🐛 Troubleshooting

### Issue: ErrImageNeverPull

**Solution:**
```bash
eval $(minikube docker-env)
docker build -t sample-nodejs-app:v1 .
kubectl delete -f k8/deployment.yaml
kubectl apply -f k8/deployment.yaml
```

### Issue: No route to host / Connection refused

**Solution:**
```bash
minikube stop
minikube start
```

### Issue: LoadBalancer Pending

**Solution:**
```bash
# Run in separate terminal
minikube tunnel
```

Or enable MetalLB:
```bash
minikube addons enable metallb
```

### Issue: Pod CrashLoopBackOff

**Check logs:**
```bash
kubectl logs <pod-name>
kubectl describe pod <pod-name>
```

### Issue: ImagePullBackOff

**Ensure image exists:**
```bash
eval $(minikube docker-env)
docker images | grep sample-nodejs-app
```

### Reset Everything

```bash
# Delete Kubernetes resources
kubectl delete -f k8/deployment.yaml
kubectl delete -f k8/service.yaml

# Delete Minikube cluster
minikube delete

# Start fresh
minikube start
```

## 📊 Monitoring and Debugging

### View Real-time Pod Status

```bash
watch kubectl get pods
```

### Check Resource Usage

```bash
kubectl top nodes
kubectl top pods
```

### View Events

```bash
kubectl get events --sort-by='.lastTimestamp'
```

### Port Forward (for testing)

```bash
kubectl port-forward service/sample-nodejs-service 8080:80
```

Access at: `http://localhost:8080`

## 🚀 Quick Start Summary

```bash
# 1. Start Minikube
minikube start

# 2. Configure Docker environment
eval $(minikube docker-env)

# 3. Build image
docker build -t sample-nodejs-app:v1 .

# 4. Deploy
kubectl apply -f k8/deployment.yaml
kubectl apply -f k8/service.yaml

# 5. Enable LoadBalancer (in separate terminal)
minikube tunnel

# 6. Access application
kubectl get svc sample-nodejs-service
```

## 📝 Notes

- Always run `eval $(minikube docker-env)` in each new terminal before building Docker images
- Keep `minikube tunnel` running for LoadBalancer access
- Use version tags (v1, v2, v3) for better version control
- The deployment script (`deploy.sh`) automates the update process

## 📄 License

MIT

## 👤 Author

Your Name

---

**Happy Deploying! 🎉**