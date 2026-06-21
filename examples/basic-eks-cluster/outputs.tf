output "vpc_id" {
  value = module.vpc.vpc_id
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "configure_kubectl_command" {
  value = module.eks.configure_kubectl_command
}

output "github_actions_role_arn" {
  description = "Set this as the AWS_GHA_ROLE_ARN secret in your GitHub repo"
  value       = module.github_actions_role.role_arn
}

output "artifacts_bucket_id" {
  value = module.artifacts_bucket.bucket_id
}
