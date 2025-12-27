# Deployment Guide

This guide walks you through deploying your Lambda function to AWS using Terraform.

## Prerequisites Checklist

- [ ] AWS CLI installed and configured
- [ ] Terraform installed (v1.0+)
- [ ] AWS credentials with appropriate permissions

## Option 1: Automated Deployment (Recommended)

Run the deployment script:

```bash
chmod +x deploy.sh
./deploy.sh
```

The script will:
1. Verify AWS credentials
2. Initialize Terraform
3. Validate configuration
4. Create deployment plan
5. Apply changes (with confirmation)
6. Test the Lambda function
7. Display outputs and helpful commands

## Option 2: Manual Deployment

### Step 1: Verify AWS Credentials

```bash
aws sts get-caller-identity
```

Expected output:
```json
{
    "UserId": "AIDAXXXXXXXXXXXXXXXXX",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/your-username"
}
```

### Step 2: Navigate to Terraform Directory

```bash
cd terraform
```

### Step 3: Initialize Terraform

```bash
terraform init
```

This will:
- Download required providers (AWS, Archive)
- Initialize the backend
- Prepare the working directory

### Step 4: Validate Configuration

```bash
terraform validate
```

### Step 5: Review the Plan

```bash
terraform plan
```

Review the resources that will be created:
- IAM Role for Lambda
- IAM Role Policy Attachment
- Lambda Function
- CloudWatch Log Group

### Step 6: Apply the Configuration

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### Step 7: Verify Deployment

After successful deployment, Terraform will output:
- Lambda function name
- Lambda function ARN
- IAM role ARN
- CloudWatch Log Group name
- Helpful commands

### Step 8: Test the Lambda Function

#### Method 1: Using Terraform Output

```bash
# Get the invoke command from Terraform output
terraform output -raw invoke_command | bash
```

#### Method 2: Manual Invocation

```bash
aws lambda invoke \
  --function-name hello-world-lambda \
  --region us-east-1 \
  --log-type Tail \
  --query 'LogResult' \
  --output text \
  response.json | base64 --decode

# View the response
cat response.json
```

Expected response:
```json
{
  "statusCode": 200,
  "headers": {
    "Content-Type": "application/json"
  },
  "body": "{\"message\": \"Hello World from AWS Lambda!\", ...}"
}
```

### Step 9: View Logs

```bash
# Get the logs command from Terraform output
terraform output -raw logs_command | bash

# Or manually
aws logs tail /aws/lambda/hello-world-lambda --follow
```

## Customization

### Change AWS Region

1. Copy the example variables file:
```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Edit `terraform.tfvars`:
```hcl
aws_region = "ap-northeast-1"  # Tokyo region
```

3. Re-run `terraform apply`

### Change Lambda Configuration

Edit `terraform.tfvars`:

```hcl
function_name      = "my-custom-lambda"
timeout            = 60
memory_size        = 256
log_retention_days = 14
```

## Troubleshooting

### Issue: "Error: error configuring Terraform AWS Provider"

**Solution**: Verify AWS credentials are configured:
```bash
aws configure list
```

### Issue: "Error: creating Lambda Function: AccessDeniedException"

**Solution**: Ensure your IAM user/role has the following permissions:
- `lambda:CreateFunction`
- `lambda:UpdateFunctionCode`
- `iam:CreateRole`
- `iam:AttachRolePolicy`
- `logs:CreateLogGroup`

### Issue: "Error: creating CloudWatch Log Group: ResourceAlreadyExistsException"

**Solution**: Delete the existing log group or import it:
```bash
terraform import aws_cloudwatch_log_group.lambda_logs /aws/lambda/hello-world-lambda
```

### Issue: Lambda function exists but handler not found

**Solution**: Check the ZIP structure:
```bash
unzip -l terraform/lambda_function.zip
```

Should show:
```
lambda_function.py
```

## Cleanup

To remove all resources:

```bash
cd terraform
terraform destroy
```

Type `yes` when prompted.

This will delete:
- Lambda function
- IAM role and policies
- CloudWatch Log Group

## Next Steps

- [ ] Add API Gateway for HTTP endpoints
- [ ] Set up remote state (S3 + DynamoDB)
- [ ] Add environment-specific configurations
- [ ] Implement CI/CD pipeline
- [ ] Add monitoring and alerting
- [ ] Add unit tests for Lambda function
- [ ] Add integration tests
