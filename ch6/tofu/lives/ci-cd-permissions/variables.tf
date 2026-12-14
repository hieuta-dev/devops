variable "environment" {
  description = "The environment (development, staging, or production) to deploy into"
  type        = string
  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "The environment must be one of: development, staging, production."
  }
  default = "development"
}

variable "reuse_github_oidc_provider" {
  description = "Use the GitHub Actions OIDC provider already registered in the AWS account"
  type        = bool
  default     = false
}

variable "enable_kms"{
    description = "If set to true, the IAM roles will have read or read & write access to the KMS key that encrypts your OpenTofu state."
    type        = string
    default     = false
}

variable "tofu_state_kms_key_arn" {
  description = "The ARN of the KMS key that encrypts your OpenTofu state. The IAM roles will have read or read & write access to this bucket."
  type        = string
  default     = ""
}

variable "region" {
  description = "The AWS region to deploy the Lambda function into"
  type        = string
  default     = "ap-southeast-2"
}



