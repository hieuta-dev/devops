provider "aws" {
  region = "ap-southeast-2"
}

module "vpc" {
  source = "../../modules/vpc"

  name              = "example-vpc"
  cidr_block        = "10.0.0.0/16"
  availability_zone = "ap-southeast-2a"
}

module "public_instance" {
  source = "../../modules/ec2-instances"

  name          = "public-instance"
  num_instances = 1
  instance_type = "t3.micro"
  ami_name      = "sample-app-packer-*"
  http_port     = 8080
  user_data     = file("${path.module}/user-data.sh")
  vpc_id        = module.vpc.vpc.id
  subnet_id     = module.vpc.public_subnet.id
  key_name = "test-vpc"
}

module "private_instance" {
  source = "../../modules/ec2-instances"

  name          = "private-instance"
  num_instances = 1
  instance_type = "t3.micro"
  ami_name      = "sample-app-packer-*"
  http_port     = 8080
  user_data     = file("${path.module}/user-data.sh")
  vpc_id        = module.vpc.vpc.id
  subnet_id     = module.vpc.private_subnet.id
  key_name = "test-vpc"
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "nat-eip"
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id     = aws_eip.nat.id
  subnet_id         = module.vpc.public_subnet.id
  connectivity_type = "public"

  depends_on = [module.vpc]

  tags = {
    Name = "public-nat-place-in-public-subnet"
  }
}

resource "aws_route_table" "private_nat" {
  vpc_id = module.vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = "private-rt"
  }
}

resource "aws_route_table_association" "private_nat" {
  subnet_id      = module.vpc.private_subnet.id
  route_table_id = aws_route_table.private_nat.id
}
