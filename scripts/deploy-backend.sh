#!/usr/bin/env bash

set -euo pipefail

AWS_REGION="${AWS_REGION:-eu-north-1}"
ECR_REPOSITORY="${ECR_REPOSITORY:?ECR_REPOSITORY is required}"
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

echo "Backend image successfully pushed: $IMAGE_URI"
