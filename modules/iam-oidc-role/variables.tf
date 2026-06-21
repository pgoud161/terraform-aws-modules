# GitHub's OIDC provider URL is the same for every AWS account, and an account
# can only have ONE OIDC provider per URL. If you call this module more than
# once in the same account, set create_oidc_provider = false on every call
# after the first.
variable "create_oidc_provider" {
  description = "Whether to create the GitHub OIDC provider in this AWS account. Set false if it already exists (an account can only have one)."
  type        = bool
  default     = true
}

variable "role_name" {
  description = "Name for the IAM role"
  type        = string
}

variable "github_org" {
  description = "GitHub organization or username (e.g. 'pgoud161')"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (without the org prefix)"
  type        = string
}

variable "github_branch" {
  description = "Branch allowed to assume this role. Use '*' to allow any branch (not recommended for production)."
  type        = string
  default     = "main"
}

variable "policy_arns" {
  description = "List of managed IAM policy ARNs to attach to the role"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional tags to apply to the role"
  type        = map(string)
  default     = {}
}
