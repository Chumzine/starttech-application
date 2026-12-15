#!/usr/bin/env bash

set -euo pipefail

AWS_REGION="${AWS_REGION:-eu-north-1}"
ECR_REPOSITORY="${ECR_REPOSITORY:-starttech-backend-api}"
EKS_CLUSTER="${EKS_CLUSTER:-starttech-cluster}"
NAMESPACE="${K8S_NAMESPACE:-starttech}"
IMAGE_TAG="${IMAGE_TAG:-latest}"

AWS_ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
IMAGE_URI="${ECR_REGISTRY}/${ECR_REPOSITORY}:${IMAGE_TAG}"

echo "Logging in to Amazon ECR..."
aws ecr get-login-password --region "$AWS_REGION" |
  docker login --username AWS --password-stdin "$ECR_REGISTRY"

echo "Building backend image..."
docker build -t "$IMAGE_URI" ./backend

echo "Pushing backend image..."
docker push "$IMAGE_URI"

echo "Configuring Kubernetes access..."
aws eks update-kubeconfig \
  --region "$AWS_REGION" \
  --name "$EKS_CLUSTER"

echo "Updating backend image in Kubernetes manifest..."
sed -i -E "s|^([[:space:]]*image: ).*|\1${IMAGE_URI}|" k8s/deployment.yaml

if ! grep -Fq "image: ${IMAGE_URI}" k8s/deployment.yaml; then
  echo "Backend image was not updated correctly."
  exit 1
fi

if grep -q "image: BACKEND_IMAGE" k8s/deployment.yaml; then
  echo "Backend image placeholder was not replaced."
  exit 1
fi

echo "Applying Kubernetes manifests..."
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/deployment.yaml

echo "Waiting for deployment rollout..."
kubectl rollout status deployment/backend-api \
  --namespace "$NAMESPACE" \
  --timeout=180s

echo "Backend deployment completed successfully."
