# terraform-aws-modules

A library of reusable, composable Terraform modules for AWS — built to be combined, not copy-pasted. Each module does one thing, takes sensible defaults, and validates its own inputs.

## Why a module library instead of one big config

Most "DevOps portfolio" Terraform is a single `main.tf` per project that gets rewritten from scratch every time. That works for a demo, but it's not how Terraform gets used on a real team: shared modules mean a VPC fix or a security improvement happens once, in one place, and every project using the module picks it up. This repo is structured the way a small platform team would actually organize shared infrastructure code.

## Modules

| Module | Purpose |
|---|---|
| [`vpc`](modules/vpc) | VPC with public/private subnets across multiple AZs, optional NAT gateways |
| [`eks`](modules/eks) | EKS cluster + managed node group with all required IAM roles |
| [`iam-oidc-role`](modules/iam-oidc-role) | IAM role assumable by GitHub Actions via OIDC — no static AWS keys |
| [`secure-s3-bucket`](modules/secure-s3-bucket) | S3 bucket with public access permanently blocked, encryption, versioning |

Each module has its own README with full input/output documentation and usage examples.

## Example: composing all four together

[`examples/basic-eks-cluster`](examples/basic-eks-cluster) wires all four modules together into a working EKS environment with a GitHub Actions deploy role and an artifacts bucket:

```hcl
module "vpc" {
  source   = "../../modules/vpc"
  name     = "demo"
  az_count = 2
}

module "eks" {
  source          = "../../modules/eks"
  cluster_name    = "demo-eks"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = concat(module.vpc.public_subnet_ids, module.vpc.private_subnet_ids)
  node_subnet_ids = module.vpc.private_subnet_ids
}

module "github_actions_role" {
  source        = "../../modules/iam-oidc-role"
  role_name     = "demo-gha-role"
  github_org    = "pgoud161"
  github_repo   = "terraform-aws-modules-demo"
  policy_arns   = ["arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"]
}

module "artifacts_bucket" {
  source      = "../../modules/secure-s3-bucket"
  bucket_name = "terraform-aws-modules-demo-artifacts"
}
```

To run it:

```bash
cd examples/basic-eks-cluster
terraform init
terraform plan
terraform apply
```

## Design principles followed throughout

1. **Validate inputs at the module boundary.** Several modules use `validation` blocks (e.g. `vpc`'s `cidr_block`, `eks`'s `node_desired_size`) so a bad input fails immediately with a clear message instead of producing a confusing error three resources deep.
2. **No hidden defaults that compromise security.** `secure-s3-bucket` has no variable to disable public access blocking — a genuinely public-facing bucket is a different use case and shouldn't share a module with one that isn't.
3. **Outputs are designed for the next module, not just for display.** `eks` exposes `cluster_oidc_issuer_url` specifically so IRSA roles can be wired up by a separate module call without `eks` needing to know anything about IAM specifics.
4. **One AWS-account-wide resource is handled explicitly.** `iam-oidc-role`'s `create_oidc_provider` flag exists because GitHub's OIDC provider can only be created once per AWS account — the module documents and handles that constraint instead of silently failing on a second call.

## Repo structure

```
.
├── modules/
│   ├── vpc/
│   ├── eks/
│   ├── iam-oidc-role/
│   └── secure-s3-bucket/
└── examples/
    └── basic-eks-cluster/
```

## Validating modules locally

```bash
cd modules/vpc   # or any module
terraform init -backend=false
terraform validate
```

Repeat for each module before relying on it in a real apply.
