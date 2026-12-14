#!/usr/bin/env bash

set -euo pipefail

AWS_REGION="${AWS_REGION:-eu-north-1}"
FRONTEND_BUCKET="${FRONTEND_BUCKET:?FRONTEND_BUCKET is required}"
CLOUDFRONT_DISTRIBUTION_ID="${CLOUDFRONT_DISTRIBUTION_ID:?CLOUDFRONT_DISTRIBUTION_ID is required}"

echo "Installing frontend dependencies..."
cd frontend
npm ci

echo "Building frontend..."
npm run build
cd ..

echo "Deploying frontend to S3..."
aws s3 sync frontend/dist/ "s3://${FRONTEND_BUCKET}/" \
  --delete \
  --region "$AWS_REGION"

echo "Invalidating CloudFront cache..."
aws cloudfront create-invalidation \
  --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" \
  --paths "/*"

echo "Frontend deployment completed successfully."
