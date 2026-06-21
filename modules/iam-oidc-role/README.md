# iam-oidc-role

Creates an IAM role that GitHub Actions can assume via OpenID Connect (OIDC) — no long-lived AWS access keys stored as GitHub secrets. The role's trust policy is scoped to a specific repo and branch, so other repos in the same org can't assume it.

## Usage

```hcl
module "github_actions_role" {
  source = "../../modules/iam-oidc-role"

  role_name     = "gitops-eks-pipeline-gha-role"
  github_org    = "pgoud161"
  github_repo   = "gitops-eks-pipeline"
  github_branch = "main"

  policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser",
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
  ]
}
```

If you're attaching this role to more than one repo's pipeline within the same AWS account, only the **first** module call should create the OIDC provider — every account can only have one:

```hcl
module "role_repo_one" {
  source               = "../../modules/iam-oidc-role"
  role_name             = "repo-one-gha-role"
  github_org            = "pgoud161"
  github_repo           = "repo-one"
  create_oidc_provider  = true   # first call creates it
}

module "role_repo_two" {
  source               = "../../modules/iam-oidc-role"
  role_name             = "repo-two-gha-role"
  github_org            = "pgoud161"
  github_repo           = "repo-two"
  create_oidc_provider  = false  # reuses the one from repo_one
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `role_name` | Name for the IAM role | `string` | n/a | yes |
| `github_org` | GitHub org/username | `string` | n/a | yes |
| `github_repo` | Repository name | `string` | n/a | yes |
| `github_branch` | Branch allowed to assume the role | `string` | `"main"` | no |
| `create_oidc_provider` | Whether to create the OIDC provider (only one per AWS account) | `bool` | `true` | no |
| `policy_arns` | Managed IAM policy ARNs to attach | `list(string)` | `[]` | no |
| `tags` | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `role_arn` | The role ARN — set this as a GitHub Actions secret (e.g. `AWS_GHA_ROLE_ARN`) |
| `role_name` | The role name |
| `oidc_provider_arn` | The OIDC provider ARN (created or looked up) |

## Design notes

- The trust policy's `StringLike` condition restricts the role to a **specific repo and branch** — without this, any workflow in any repo in your GitHub org could assume the role, which defeats the purpose of using OIDC over static keys in the first place.
- This is the exact pattern used in the `gitops-eks-pipeline` and `security-compliance-pipeline` projects' GitHub Actions workflows, factored out here so it doesn't need to be hand-written again for every new pipeline.
