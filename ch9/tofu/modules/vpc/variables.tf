# ---------------------------------------------------------------------------------------------------------------------
# REQUIRED PARAMETERS
# ---------------------------------------------------------------------------------------------------------------------

variable "name" {
  description = "The name for the VPC and all other resources"
  type        = string
}

variable "cidr_block" {
  description = "The IP address range, in CIDR notation, to use for this VPC."
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for the public and private subnets and the default security subnet."
  type        = string
  nullable    = false
}

variable "security_subnet_numbers_by_az" {
  description = "Stable subnet numbers (20 to 31) for security subnets, keyed by Availability Zone. Defaults to subnet number 20 in availability_zone."
  type        = map(number)
  default     = null

  validation {
    condition = var.security_subnet_numbers_by_az == null ? true : (
      length(var.security_subnet_numbers_by_az) > 0 &&
      length(distinct(values(var.security_subnet_numbers_by_az))) == length(var.security_subnet_numbers_by_az) &&
      alltrue([
        for number in values(var.security_subnet_numbers_by_az) :
        try(number >= 20 && number <= 31 && number == floor(number), false)
      ])
    )
    error_message = "Assign each security subnet a distinct integer from 20 to 31 and configure at least one Availability Zone."
  }
}
