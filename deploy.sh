#!/bin/bash

VERSION=$1

if [ -z "$VERSION" ]; then
    echo "Usage: ./update-deploy.sh <version>"
    exit 1
fi

echo "Switching to Minikube Docker environment..."
eval $(minikube docker-env)

echo "Building Docker image version $VERSION..."
docker build -t sample-nodejs-app:$VERSION .

echo "Updating Kubernetes deployment..."
kubectl set image deployment/sample-nodejs-deployment sample-nodejs-container=sample-nodejs-app:$VERSION

echo "Watching rollout status..."
kubectl rollout status deployment/sample-nodejs-deployment

echo "Deployment complete!"
kubectl get pods