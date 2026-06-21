terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "../../modules/vpc"

  name     = "demo"
  az_count = 2

  tags = {
    Environment = "demo"
    ManagedBy   = "terraform"
  }
}

module "eks" {
  source = "../../modules/eks"

  cluster_name    = "demo-eks"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = concat(module.vpc.public_subnet_ids, module.vpc.private_subnet_ids)
  node_subnet_ids = module.vpc.private_subnet_ids

  node_instance_types = ["t3.medium"]
  node_min_size       = 1
  node_max_size       = 3
  node_desired_size   = 2

  tags = {
    Environment = "demo"
    ManagedBy   = "terraform"
  }
}

module "github_actions_role" {
  source = "../../modules/iam-oidc-role"

  role_name     = "demo-gha-role"
  github_org    = var.github_org
  github_repo   = var.github_repo
  github_branch = "main"

  policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser",
  ]

  tags = {
    Environment = "demo"
    ManagedBy   = "terraform"
  }
}

module "artifacts_bucket" {
  source = "../../modules/secure-s3-bucket"

  bucket_name               = "${var.github_repo}-demo-artifacts"
  enable_versioning         = true
  lifecycle_expiration_days = 30

  tags = {
    Environment = "demo"
    ManagedBy   = "terraform"
  }
}
