output "role_arn" {
  description = "ARN of the IAM role — set this as the AWS_GHA_ROLE_ARN secret in your GitHub repo"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.this.name
}

output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider used (whether created by this call or looked up from an existing one)"
  value       = local.oidc_provider_arn
}
