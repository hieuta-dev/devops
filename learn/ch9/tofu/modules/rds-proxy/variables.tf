variable "name" {
  type    = string
  default = "postgres-proxy"
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "rds_security_group_id" {
  type = string
}

variable "db_instance_identifier" {
  type = string
}

variable "secret_arn" {
  type = string
}

variable "region" {
  type    = string
  default = "ap-southeast-2"
}