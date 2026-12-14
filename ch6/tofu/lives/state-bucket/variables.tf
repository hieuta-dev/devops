variable "environment" {
  description = "The environment (development, staging, or production) to deploy into"
  type        = string
  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "The environment must be one of: development, staging, production."
  }
  default = "development"
}

variable "region" {
  description = "The AWS region to deploy the Lambda function into"
  type        = string
  default     = "ap-southeast-2"
}
