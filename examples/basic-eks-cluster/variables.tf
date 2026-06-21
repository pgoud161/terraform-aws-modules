variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "github_org" {
  description = "GitHub org/username that owns the repo using this infrastructure"
  type        = string
  default     = "pgoud161"
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = "terraform-aws-modules-demo"
}
