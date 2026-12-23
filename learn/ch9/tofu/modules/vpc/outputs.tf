output "vpc" {
  description = "All the data on the VPC"
  value       = aws_vpc.vpc
}

output "public_subnet" {
  description = "The public subnet."
  value       = aws_subnet.public
}

output "private_subnet" {
  description = "The private subnet."
  value       = aws_subnet.private
}

output "security_subnet_ids" {
  description = "IDs of the isolated security subnets, keyed by Availability Zone."
  value       = { for az, subnet in aws_subnet.security : az => subnet.id }
}
output "public_subnet_ids" {
  description = "List of public subnet IDs."
  value       = [aws_subnet.public.id]
}
output "public_route_table" {
  description = "All the data on the public route table"
  value       = aws_route_table.public
}
