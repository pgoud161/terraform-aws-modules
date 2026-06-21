# eks

Creates an EKS cluster with a managed node group and all required IAM roles/policy attachments for both the control plane and worker nodes.

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"
  name   = "my-app"
}

module "eks" {
  source = "../../modules/eks"

  cluster_name     = "my-app-eks"
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = concat(module.vpc.public_subnet_ids, module.vpc.private_subnet_ids)
  node_subnet_ids  = module.vpc.private_subnet_ids   # nodes only in private subnets

  node_instance_types = ["t3.medium"]
  node_min_size       = 1
  node_max_size       = 4
  node_desired_size   = 2
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `cluster_name` | Name of the EKS cluster | `string` | n/a | yes |
| `cluster_version` | Kubernetes version | `string` | `"1.30"` | no |
| `vpc_id` | VPC ID | `string` | n/a | yes |
| `subnet_ids` | Subnets for control plane ENIs | `list(string)` | n/a | yes |
| `node_subnet_ids` | Subnets for worker nodes | `list(string)` | n/a | yes |
| `node_instance_types` | EC2 instance types for nodes | `list(string)` | `["t3.medium"]` | no |
| `node_min_size` | Minimum node count | `number` | `1` | no |
| `node_max_size` | Maximum node count | `number` | `3` | no |
| `node_desired_size` | Desired node count | `number` | `2` | no |
| `endpoint_public_access` | Whether the API server is publicly reachable | `bool` | `true` | no |
| `tags` | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `cluster_name` | EKS cluster name |
| `cluster_endpoint` | API server endpoint |
| `cluster_arn` | Cluster ARN |
| `cluster_oidc_issuer_url` | OIDC issuer URL — needed for IRSA (IAM Roles for Service Accounts) |
| `node_role_arn` | IAM role ARN used by worker nodes |
| `configure_kubectl_command` | Ready-to-run `aws eks update-kubeconfig` command |

## Design notes

- Worker nodes are placed only in `node_subnet_ids` (intended to be private subnets) — keeping compute off the public internet even if the control plane endpoint is public.
- `cluster_oidc_issuer_url` is exposed specifically so a separate `iam-oidc-role` module call can attach IRSA roles to specific Kubernetes service accounts without this module needing to know about them — keeps the module focused on one thing.
- Node group uses `update_config.max_unavailable = 1` so rolling node upgrades don't take down more than one node at a time.
