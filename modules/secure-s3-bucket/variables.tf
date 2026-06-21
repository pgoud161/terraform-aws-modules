variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string
}

variable "enable_versioning" {
  description = "Whether to enable versioning on the bucket"
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "KMS key ARN for server-side encryption. If null, uses AWS-managed SSE-S3 encryption instead of a customer-managed KMS key."
  type        = string
  default     = null
}

variable "lifecycle_expiration_days" {
  description = "Number of days after which objects are automatically deleted. Set to 0 to disable lifecycle expiration."
  type        = number
  default     = 0
}

variable "tags" {
  description = "Additional tags to apply to the bucket"
  type        = map(string)
  default     = {}
}
