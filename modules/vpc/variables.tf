variable "name" {
  description = "Name prefix for all resources in this VPC"
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid CIDR block, e.g. 10.0.0.0/16."
  }
}

variable "az_count" {
  description = "Number of Availability Zones to span (each gets a public + private subnet)"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 6
    error_message = "az_count must be between 2 and 6."
  }
}

variable "enable_nat_gateway" {
  description = "Whether to create NAT gateways for private subnet outbound traffic. Set false to save cost in dev environments where private subnets don't need outbound internet."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a single shared NAT gateway instead of one per AZ. Cheaper, but creates a single point of failure — not recommended for production."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
