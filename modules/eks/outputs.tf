output "cluster_name" {
  description = "The name of the EKS cluster"
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "The API server endpoint for the EKS cluster"
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_arn" {
  description = "The ARN of the EKS cluster"
  value       = aws_eks_cluster.this.arn
}

output "cluster_oidc_issuer_url" {
  description = "The OIDC issuer URL for the cluster — needed to set up IAM Roles for Service Accounts (IRSA)"
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "node_role_arn" {
  description = "The ARN of the IAM role used by worker nodes"
  value       = aws_iam_role.node.arn
}

output "configure_kubectl_command" {
  description = "Command to configure kubectl to point at this cluster"
  value       = "aws eks update-kubeconfig --name ${aws_eks_cluster.this.name}"
}
