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

output "public_route_table" {
  description = "All the data on the public route table"
  value       = aws_route_table.public
}
