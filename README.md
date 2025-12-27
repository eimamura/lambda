# AWS Lambda with Terraform - Minimal Setup

This project demonstrates a minimal AWS Lambda deployment using Terraform with Python 3.12 runtime.

## Prerequisites

- **AWS CLI** configured with valid credentials
  ```bash
  aws sts get-caller-identity
  ```
- **Terraform** installed (v1.0+)
- **Python 3.12** (for local testing)

## Project Structure

```
lambda/
├── README.md              # This file
├── terraform/             # Infrastructure as Code
│   ├── main.tf           # Main Terraform configuration
│   ├── variables.tf      # Variable definitions
│   ├── outputs.tf        # Output values
│   └── terraform.tfvars.example  # Example variables
└── src/                   # Lambda source code
    └── lambda_function.py # Python handler
```

## Quick Start

### 1. Verify AWS Credentials

```bash
aws sts get-caller-identity
```

### 2. Navigate to Terraform Directory

```bash
cd terraform
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the Plan

```bash
terraform plan
```

### 5. Deploy

```bash
terraform apply
```

### 6. Test the Lambda Function

```bash
aws lambda invoke \
  --function-name hello-world-lambda \
  --region us-east-1 \
  --log-type Tail \
  --query 'LogResult' \
  --output text \
  response.json | base64 --decode

cat response.json
```

### 7. Clean Up

```bash
terraform destroy
```

## Configuration

### Region

Default region is `us-east-1`. To change:

1. Copy `terraform.tfvars.example` to `terraform.tfvars`
2. Edit the region value
3. Run `terraform apply`

### Lambda Function Name

Modify the `function_name` variable in `variables.tf` or override in `terraform.tfvars`.

## Architecture

- **Runtime**: Python 3.12
- **Deployment**: ZIP package
- **Networking**: No VPC (public Lambda)
- **Logging**: CloudWatch Logs (automatic)
- **State**: Local (no remote backend)

## Observability

Lambda logs are automatically sent to CloudWatch Logs:

```bash
aws logs tail /aws/lambda/hello-world-lambda --follow
```

## Top 5 Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| AWS authentication/permission failure | Verify `aws sts get-caller-identity` before deployment |
| Runtime/handler name mismatch | Handler is explicitly set to `lambda_function.lambda_handler` |
| ZIP path structure error | Terraform archives from `src/` directory with proper structure |
| CloudWatch Logs permission missing | IAM role includes `AWSLambdaBasicExecutionRole` policy |
| Windows ZIP corruption | Use Terraform's `archive_file` data source for cross-platform compatibility |

## Next Steps

- Add API Gateway for HTTP endpoints
- Implement remote state (S3 + DynamoDB)
- Add CI/CD pipeline
- Add environment-specific configurations
- Implement monitoring and alerting

## License

MIT
