#!/bin/bash
# Deployment script for Electricity Market Predictor

PROJECT_ID=$(gcloud config get-value project)
SERVICE_NAME="electricity-market-api"
REGION="us-central1"

echo "🚀 Starting deployment for project: $PROJECT_ID"

# 1. Enable necessary services
gcloud services enable artifactregistry.googleapis.com run.googleapis.com cloudbuild.googleapis.com

# 2. Create Artifact Registry repository if it doesn't exist
gcloud artifacts repositories create market-models --repository-format=docker --location=$REGION || true

# 3. Build and Push using Cloud Build
echo "📦 Building container..."
gcloud builds submit --tag gcr.io/$PROJECT_ID/$SERVICE_NAME

# 4. Deploy to Cloud Run
echo "🌐 Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
  --image gcr.io/$PROJECT_ID/$SERVICE_NAME \
  --platform managed \
  --region $REGION \
  --allow-unauthenticated \
  --memory 1Gi \
  --cpu 1

echo "✅ Deployment Complete!"