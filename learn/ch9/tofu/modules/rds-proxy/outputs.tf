output "proxy_endpoint" {
  value = aws_db_proxy.main.endpoint
}

output "proxy_arn" {
  value = aws_db_proxy.main.arn
}

output "security_group_id" {
  description = "Security group ID of the RDS Proxy"
  value       = aws_security_group.rds_proxy.id
}