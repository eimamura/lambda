output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.hello_world.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.hello_world.arn
}

output "lambda_function_url" {
  description = "Public URL of the Lambda function"
  value       = aws_lambda_function_url.lambda_url.function_url
}

output "lambda_role_arn" {
  description = "ARN of the Lambda IAM role"
  value       = aws_iam_role.lambda_role.arn
}

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = aws_ecr_repository.lambda_repo.repository_url
}

output "ecr_registry_id" {
  description = "Registry ID for ECR"
  value       = aws_ecr_repository.lambda_repo.registry_id
}

output "cloudwatch_log_group" {
  description = "CloudWatch Log Group name"
  value       = aws_cloudwatch_log_group.lambda_logs.name
}

output "invoke_command" {
  description = "AWS CLI command to invoke the Lambda function"
  value       = "aws lambda invoke --function-name ${aws_lambda_function.hello_world.function_name} --region ${var.aws_region} --log-type Tail --query 'LogResult' --output text response.json | base64 --decode"
}

output "logs_command" {
  description = "AWS CLI command to tail Lambda logs"
  value       = "aws logs tail ${aws_cloudwatch_log_group.lambda_logs.name} --follow"
}
