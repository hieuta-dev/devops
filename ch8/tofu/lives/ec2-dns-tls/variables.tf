variable "app_http_port" {
    type = number
    default = 8080
}

variable "app_https_port" {
    type = number
    default = 443
}

variable "certificate_arn" {
    type = string
    default = "arn:aws:secretsmanager:ap-southeast-2:008631570742:secret:certificate-rI35CP"
}