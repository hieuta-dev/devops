variable "name" {
  description = "The URL the identity provider uses for OIDC"
  type        = string
  default     = "lambda-sample"
}
variable "environment" {
  description = "The environment (e.g., dev, stage, prod) to deploy into"
  type        = string
  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "The environment must be one of: dev, stage, prod."
  }
  default = "dev"  
}