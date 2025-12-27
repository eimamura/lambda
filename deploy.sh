#!/bin/bash
# Deployment script for AWS Lambda with Container Image

set -e  # Exit on error

echo "========================================="
echo "AWS Lambda Container Deployment Script"
echo "========================================="
echo ""

# Step 1: Verify AWS credentials
echo "Step 1: Verifying AWS credentials..."
aws sts get-caller-identity
if [ $? -ne 0 ]; then
    echo "ERROR: AWS credentials not configured properly"
    exit 1
fi
echo "✓ AWS credentials verified"
echo ""

# Step 2: Initialize Terraform
echo "Step 2: Initializing Terraform..."
cd terraform
terraform init
echo "✓ Terraform initialized"
echo ""

# Step 3: Create ECR Repository
echo "Step 3: Creating ECR repository (if not exists)..."
terraform apply -target=aws_ecr_repository.lambda_repo -auto-approve
REPO_URL=$(terraform output -raw ecr_repository_url)
REGISTRY_ID=$(terraform output -raw ecr_registry_id)
REGION=$(terraform output -raw aws_region 2>/dev/null || echo "us-east-1")
echo "✓ ECR Repository: $REPO_URL"
echo ""

# Step 4: Docker Login
echo "Step 4: Logging into Amazon ECR..."
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY_ID.dkr.ecr.$REGION.amazonaws.com"
echo "✓ Docker login successful"
echo ""

# Step 5: Build and Push Docker Image
echo "Step 5: Building and pushing Docker image..."
cd ..
docker build -t hello-world-lambda ./src
docker tag hello-world-lambda:latest "$REPO_URL:latest"
docker push "$REPO_URL:latest"
echo "✓ Docker image pushed to ECR"
echo ""

# Step 6: Deploy Lambda
echo "Step 6: Deploying Lambda function..."
cd terraform
terraform apply -auto-approve
echo "✓ Lambda function deployed successfully!"
echo ""

# Step 7: Show outputs
echo "========================================="
echo "Deployment Information"
echo "========================================="
terraform output
echo ""

# Step 8: Test the function
echo "Step 7: Testing Lambda function..."
FUNCTION_NAME=$(terraform output -raw lambda_function_name)

echo "Invoking Lambda function: $FUNCTION_NAME"
aws lambda invoke \
    --function-name "$FUNCTION_NAME" \
    --region "$REGION" \
    --log-type Tail \
    --query 'LogResult' \
    --output text \
    response.json | base64 --decode

echo ""
echo "Response:"
cat response.json | jq '.' 2>/dev/null || cat response.json
echo ""

echo "========================================="
echo "✓ Deployment Complete!"
echo "========================================="
