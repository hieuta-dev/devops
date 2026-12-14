output "public_instance_public_ip" {
  description = "Public IPv4 address of the public EC2 instance."
  value       = one(module.public_instance.public_ips)
}

output "public_instance_private_ip" {
  description = "Private IPv4 address of the public EC2 instance."
  value       = one(module.public_instance.private_ips)
}

output "private_instance_private_ip" {
  description = "Private IPv4 address of the private EC2 instance."
  value       = one(module.private_instance.private_ips)
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway."
  value       = aws_nat_gateway.main.id
}

output "nat_public_ip" {
  description = "Public IPv4 address of the NAT gateway."
  value       = aws_eip.nat.public_ip
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = module.vpc.public_subnet.id
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = module.vpc.private_subnet.id
}
