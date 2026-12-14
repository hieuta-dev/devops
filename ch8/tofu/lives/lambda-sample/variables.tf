variable "name" {
  description = "The URL the identity provider uses for OIDC"
  type        = string
  default     = "lambda-sample"
}


variable "hosted_zone_id" {
  type = string
  default = ""
}

variable "environment" {
  description = "The environment (development, staging, or production) to deploy into"
  type        = string
  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "The environment must be one of: development, staging, production."
  }
  default = "development"
}

variable "memory_size" {
  description = "The amount of memory (in MB) to allocate to the Lambda function"
  type        = number
  default     = 128
}

variable "region" {
  description = "The AWS region to deploy the Lambda function into"
  type        = string
  default     = "ap-southeast-2"
}

variable "acme_email" {
  type = string
  default = "truonganhhieu1930@gmail.com"
}