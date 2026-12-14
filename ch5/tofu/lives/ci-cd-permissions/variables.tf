variable "environment" {
  description = "The environment (e.g., dev, stage, prod) to deploy into"
  type        = string
  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "The environment must be one of: dev, stage, prod."
  }
  default = "dev"  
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
