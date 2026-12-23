variable "username" {
  description = "Username for master DB user."
  type        = string
  default = "admin123"
}

variable "password" {
  description = "Password for master DB user."
  type        = string
  sensitive   = true
  default = "meomeo123"
}

