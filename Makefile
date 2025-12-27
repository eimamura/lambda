.PHONY: help init plan apply deploy test logs destroy clean fmt validate docker-build docker-push docker-login

# Default target
help:
	@echo "AWS Lambda Container Deployment"
	@echo ""
	@echo "Available targets:"
	@echo "  make init          - Initialize Terraform"
	@echo "  make validate      - Validate Terraform configuration"
	@echo "  make fmt           - Format Terraform files"
	@echo "  make plan          - Create Terraform plan"
	@echo "  make apply         - Apply Terraform changes"
	@echo "  make docker-login  - Login to Amazon ECR"
	@echo "  make docker-build  - Build Docker image"
	@echo "  make docker-push   - Push Docker image to ECR"
	@echo "  make deploy        - Full deployment (init + ecr-repo + docker-push + apply)"
	@echo "  make test          - Test Lambda function"
	@echo "  make logs          - Tail Lambda logs"
	@echo "  make destroy       - Destroy all resources"
	@echo "  make clean         - Clean temporary files"
	@echo ""

# Initialize Terraform
init:
	@echo "Initializing Terraform..."
	cd terraform && terraform init

# Validate configuration
validate:
	@echo "Validating Terraform configuration..."
	cd terraform && terraform validate

# Format Terraform files
fmt:
	@echo "Formatting Terraform files..."
	cd terraform && terraform fmt -recursive

# Create plan
plan:
	@echo "Creating Terraform plan..."
	cd terraform && terraform plan

# Apply changes
apply:
	@echo "Applying Terraform changes..."
	cd terraform && terraform apply

# Docker Login to ECR
docker-login:
	@echo "Logging into Amazon ECR..."
	cd terraform && \
	REGION=$$(terraform output -raw aws_region 2>/dev/null || echo "us-east-1") && \
	REGISTRY_ID=$$(terraform output -raw ecr_registry_id 2>/dev/null) && \
	aws ecr get-login-password --region $$REGION | docker login --username AWS --password-stdin $$REGISTRY_ID.dkr.ecr.$$REGION.amazonaws.com

# Build Docker image
docker-build:
	@echo "Building Docker image..."
	docker build -t hello-world-lambda ./src

# Push Docker image to ECR
docker-push: docker-login
	@echo "Pushing Docker image..."
	cd terraform && \
	REPO_URL=$$(terraform output -raw ecr_repository_url 2>/dev/null) && \
	docker tag hello-world-lambda:latest $$REPO_URL:latest && \
	docker push $$REPO_URL:latest

# Full deployment
# Note: First apply creates the ECR repo, then we push, then apply again to update Lambda
deploy: init validate fmt
	@echo "Step 1: Creating ECR repository..."
	cd terraform && terraform apply -target=aws_ecr_repository.lambda_repo -auto-approve
	@echo "Step 2: Building and pushing image..."
	$(MAKE) docker-build
	$(MAKE) docker-push
	@echo "Step 3: Deploying Lambda function..."
	cd terraform && terraform apply -auto-approve
	@echo "Deployment complete!"

# Test Lambda function
test:
	@echo "Testing Lambda function..."
	@cd terraform && \
	FUNCTION_NAME=$$(terraform output -raw lambda_function_name 2>/dev/null || echo "hello-world-lambda") && \
	AWS_REGION=$$(terraform output -raw aws_region 2>/dev/null || echo "us-east-1") && \
	aws lambda invoke \
		--function-name $$FUNCTION_NAME \
		--region $$AWS_REGION \
		--log-type Tail \
		--query 'LogResult' \
		--output text \
		response.json | base64 --decode && \
	echo "" && \
	echo "Response:" && \
	cat response.json | jq '.' 2>/dev/null || cat response.json

# Tail logs
logs:
	@cd terraform && \
	FUNCTION_NAME=$$(terraform output -raw lambda_function_name 2>/dev/null || echo "hello-world-lambda") && \
	aws logs tail /aws/lambda/$$FUNCTION_NAME --follow

# Destroy resources
destroy:
	@echo "Destroying all resources..."
	cd terraform && terraform destroy

# Clean temporary files
clean:
	@echo "Cleaning temporary files..."
	rm -f terraform/response.json
	rm -f terraform/tfplan
	rm -f terraform/.terraform.lock.hcl
	rm -rf terraform/.terraform
	@if [ $$(docker images -q hello-world-lambda 2>/dev/null) ]; then docker rmi hello-world-lambda; fi
	@echo "Clean complete!"
