#!/bin/bash
# scripts/deploy.sh

set -euo pipefail

# --- Configuration ---
REGION="eu-north-1"
REPO_NAME="linkedin-backend"
# ---------------------

echo "🔍 Getting AWS configuration..."
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_URL="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME"
IMAGE_TAG=$(git rev-parse --short HEAD 2>/dev/null || date +%s)

# 1. Generate API Key
echo "🔑 Generating API Key..."
export API_KEY=$(openssl rand -hex 16)

# 2. Apply Terraform FIRST (creates ECR + EC2)
echo "🚀 Applying Infrastructure..."
cd infra
terraform init -input=false
terraform apply -auto-approve

EC2_IP=$(terraform output -raw ec2_public_ip)
BUCKET=$(terraform output -raw s3_bucket_name)
FRONTEND_URL=$(terraform output -raw s3_website_url)

cd ..

# 3. Login to ECR
echo "🔐 Logging into ECR..."
aws ecr get-login-password --region $REGION \
| docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

# 4. Build & Push Image
echo "🐳 Building Docker image..."
docker build -t $REPO_NAME ./src

echo "🏷 Tagging image..."
docker tag $REPO_NAME:latest $ECR_URL:$IMAGE_TAG
docker tag $REPO_NAME:latest $ECR_URL:latest

echo "📤 Pushing image..."
docker push $ECR_URL:$IMAGE_TAG
docker push $ECR_URL:latest

# 5. Generate Frontend Config
echo "🧩 Injecting frontend config..."
export API_URL="http://$EC2_IP"
envsubst < frontend/script.template.js > frontend/script.js

# 6. Upload Frontend
echo "📤 Syncing frontend to S3..."
aws s3 sync frontend/ s3://$BUCKET --delete

# 7. Wait for EC2 to be ready
echo "⏳ Waiting for EC2 to be ready..."
chmod 400 infra/linkedin-key.pem 2>/dev/null || true
for i in {1..12}; do
  if ssh -i infra/linkedin-key.pem -o StrictHostKeyChecking=no -o ConnectTimeout=5 ubuntu@$EC2_IP "echo ready" 2>/dev/null; then
    break
  fi
  sleep 10
done

# 8. Restart Backend Container (with correct image tag)
echo "🔄 Deploying backend on EC2..."
ssh -i infra/linkedin-key.pem -o StrictHostKeyChecking=no ubuntu@$EC2_IP << EOF
set -ex

aws ecr get-login-password --region $REGION \
| docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

docker pull $ECR_URL:$IMAGE_TAG

docker stop backend || true
docker rm backend || true

docker run -d \
  --restart unless-stopped \
  -p 8000:8000 \
  --name backend \
  -e API_KEY="$API_KEY" \
  $ECR_URL:$IMAGE_TAG
EOF

# 9. Output
echo ""
echo "✅ DEPLOYMENT COMPLETE!"
echo "------------------------------------------------"
echo "🌐 Frontend: http://$FRONTEND_URL"
echo "📡 Backend:  http://$EC2_IP:8000"
echo "🔐 API Key:  $API_KEY"
echo "------------------------------------------------"