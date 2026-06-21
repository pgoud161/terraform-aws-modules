# vpc

Creates a VPC with public and private subnets spread across multiple Availability Zones, with optional NAT gateways for private subnet outbound traffic.

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name     = "my-app"
  cidr_block = "10.0.0.0/16"
  az_count = 2

  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

### Cost-conscious dev/test setup

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name               = "my-app-dev"
  az_count           = 2
  single_nat_gateway = true   # one NAT instead of one per AZ — cheaper, less resilient
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `name` | Name prefix for all resources | `string` | n/a | yes |
| `cidr_block` | CIDR block for the VPC | `string` | `"10.0.0.0/16"` | no |
| `az_count` | Number of AZs to span (2-6) | `number` | `2` | no |
| `enable_nat_gateway` | Create NAT gateways for private subnet egress | `bool` | `true` | no |
| `single_nat_gateway` | Use one shared NAT instead of one per AZ | `bool` | `false` | no |
| `tags` | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | The ID of the VPC |
| `vpc_cidr_block` | The CIDR block of the VPC |
| `public_subnet_ids` | List of public subnet IDs |
| `private_subnet_ids` | List of private subnet IDs |
| `availability_zones` | List of AZs used |
| `nat_gateway_ids` | List of NAT Gateway IDs |

## Design notes

- Public subnets are tagged `kubernetes.io/role/elb`, private subnets `kubernetes.io/role/internal-elb` — required for the AWS Load Balancer Controller to auto-discover subnets when used with EKS.
- `single_nat_gateway` exists because one NAT gateway per AZ is the production-correct choice (no single point of failure) but costs roughly $32/month per gateway — the toggle lets the same module serve both a $96/mo production VPC and a $32/mo dev VPC without duplicating code.
