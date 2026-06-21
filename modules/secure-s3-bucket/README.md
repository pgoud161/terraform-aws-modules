# secure-s3-bucket

Creates an S3 bucket with public access blocked, encryption enabled, and versioning on by default. This module has **no variable to disable public access blocking** — that's intentional, not an oversight (see Design notes).

## Usage

```hcl
module "artifacts_bucket" {
  source = "../../modules/secure-s3-bucket"

  bucket_name        = "my-app-build-artifacts"
  enable_versioning  = true

  tags = {
    Environment = "production"
  }
}
```

### With customer-managed KMS encryption and lifecycle expiration

```hcl
module "logs_bucket" {
  source = "../../modules/secure-s3-bucket"

  bucket_name               = "my-app-access-logs"
  kms_key_arn               = aws_kms_key.logs.arn
  lifecycle_expiration_days = 90   # auto-delete logs after 90 days
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `bucket_name` | Globally unique bucket name | `string` | n/a | yes |
| `enable_versioning` | Enable object versioning | `bool` | `true` | no |
| `kms_key_arn` | KMS key for SSE-KMS encryption; if null, uses SSE-S3 | `string` | `null` | no |
| `lifecycle_expiration_days` | Auto-delete objects after N days (0 disables) | `number` | `0` | no |
| `tags` | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `bucket_id` | Bucket name |
| `bucket_arn` | Bucket ARN |
| `bucket_regional_domain_name` | Regional domain name |

## Design notes

- **Public access blocking is not configurable.** This is deliberate: a bucket that genuinely needs public access (static website hosting, for example) is a different use case with different risk tradeoffs, and should use a separate, explicitly-named module rather than a toggle on this one that someone could flip without fully considering the consequences. This mirrors the actual lesson from the `security-compliance-pipeline` project's OPA policy, which blocks public S3 ACLs outright — the module enforces the same rule structurally instead of relying on a reviewer to catch it in a PR.
- Encryption defaults to SSE-S3 (AES256) with no extra configuration required; passing `kms_key_arn` upgrades to SSE-KMS for workloads that need customer-managed key control (common in HIPAA/SOC2 environments where key rotation and access auditing need to be demonstrable).
