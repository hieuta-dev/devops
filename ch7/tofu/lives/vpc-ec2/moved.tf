# Preserve resources in ap-southeast-2a when returning to single-zone addresses.
moved {
  from = module.vpc.aws_subnet.public["ap-southeast-2a"]
  to   = module.vpc.aws_subnet.public
}

moved {
  from = module.vpc.aws_subnet.private["ap-southeast-2a"]
  to   = module.vpc.aws_subnet.private
}

moved {
  from = module.vpc.aws_route_table_association.public["ap-southeast-2a"]
  to   = module.vpc.aws_route_table_association.public
}

moved {
  from = module.public_instance["ap-southeast-2a"]
  to   = module.public_instance
}

moved {
  from = module.private_instance["ap-southeast-2a"]
  to   = module.private_instance
}

moved {
  from = aws_eip.nat["ap-southeast-2a"]
  to   = aws_eip.nat
}

moved {
  from = aws_nat_gateway.main["ap-southeast-2a"]
  to   = aws_nat_gateway.main
}

moved {
  from = aws_route_table.private_nat["ap-southeast-2a"]
  to   = aws_route_table.private_nat
}

moved {
  from = aws_route_table_association.private_nat["ap-southeast-2a"]
  to   = aws_route_table_association.private_nat
}
