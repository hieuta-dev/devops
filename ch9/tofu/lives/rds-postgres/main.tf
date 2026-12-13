provider "aws" {
  region = "ap-southeast-2"
}

locals {
  vpc_id             = module.vpc.vpc.id
  private_subnet_ids = values(module.vpc.security_subnet_ids)
}

module "vpc" {
  source            = "../../modules/vpc"
  name              = "bank"
  cidr_block        = "10.0.0.0/16"
  availability_zone = "ap-southeast-2a"

  security_subnet_numbers_by_az = {
    ap-southeast-2a = 20
    ap-southeast-2b = 21
  }
}

module "rds_postgres" {
  source = "../../modules/rds-postgres"

  name                    = "bank"
  instance_class          = "db.t4g.micro"
  allocated_storage       = 20
  username                = var.username
  password                = var.password
  postgres_version        = "16.16"
  backup_retention_period = 14
  backup_window           = "04:00-05:00"

  vpc_config = {
    vpc_id     = local.vpc_id
    subnet_ids = local.private_subnet_ids
  }
}

resource "aws_secretsmanager_secret" "postgres" {
  name        = "bank/postgres-credentials"
  description = "Database credentials for bank"

  tags = {
    Name = "bank-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "postgres" {
  secret_id = aws_secretsmanager_secret.postgres.id

  secret_string = jsonencode({
    username = var.username
    password = var.password
  })
}


module "rds_proxy" {
  source = "../../modules/rds-proxy"

  name                   = "bank-proxy"
  vpc_id                 = local.vpc_id
  private_subnet_ids     = local.private_subnet_ids
  rds_security_group_id  = module.rds_postgres.security_group_id
  db_instance_identifier = module.rds_postgres.identifier
  secret_arn             = aws_secretsmanager_secret.postgres.arn

  depends_on = [aws_secretsmanager_secret_version.postgres]
}



module "app" {
  source = "../../modules/lambda"

  name        = "lambda-rds-app"
  vpc_id      = local.vpc_id
  subnet_ids  = local.private_subnet_ids
  src_dir     = "${path.module}/src"
  handler     = "app.handler"
  runtime     = "nodejs20.x"
  memory_size = 128
  timeout     = 20

  environment_variables = {
    NODE_ENV    = "production"
    DB_NAME     = module.rds_postgres.db_name
    DB_HOST     = module.rds_proxy.proxy_endpoint
    DB_PORT     = module.rds_postgres.port
    DB_USERNAME = var.username
    DB_PASSWORD = var.password
  }

  create_url = true
}




resource "aws_security_group_rule" "proxy_ingress" {
  type                     = "ingress"
  protocol                 = "tcp"
  from_port                = 5432
  to_port                  = 5432
  security_group_id        = module.rds_proxy.security_group_id
  source_security_group_id = module.app.security_group_id
}

resource "aws_vpc_security_group_egress_rule" "app_to_proxy" {
  security_group_id            = module.app.security_group_id
  referenced_security_group_id = module.rds_proxy.security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}




# Temp


data "aws_subnet" "ssm_public" {
  vpc_id            = local.vpc_id
  availability_zone = "ap-southeast-2a"

  tags = {
    Name = "bank-public"
  }
}

data "aws_ssm_parameter" "ssm_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

resource "aws_iam_role" "ssm_temp" {
  name = "bank-ssm-temp-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_temp" {
  role       = aws_iam_role.ssm_temp.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_temp" {
  name = "bank-ssm-temp-profile"
  role = aws_iam_role.ssm_temp.name
}

resource "aws_security_group" "ssm_temp" {
  name        = "bank-ssm-temp-sg"
  description = "Temporary SSM access host"
  vpc_id      = local.vpc_id
}

resource "aws_security_group_rule" "ssm_temp_https" {
  type              = "egress"
  protocol          = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ssm_temp.id
}

resource "aws_security_group_rule" "ssm_temp_to_proxy" {
  type                     = "egress"
  protocol                 = "tcp"
  from_port                = 5432
  to_port                  = 5432
  security_group_id        = aws_security_group.ssm_temp.id
  source_security_group_id = module.rds_proxy.security_group_id
}

resource "aws_security_group_rule" "proxy_from_ssm_temp" {
  type                     = "ingress"
  protocol                 = "tcp"
  from_port                = 5432
  to_port                  = 5432
  security_group_id        = module.rds_proxy.security_group_id
  source_security_group_id = aws_security_group.ssm_temp.id
}

resource "aws_instance" "ssm_temp" {
  ami           = data.aws_ssm_parameter.ssm_ami.value
  instance_type = "t4g.micro"

  subnet_id                   = data.aws_subnet.ssm_public.id
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.ssm_temp.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ssm_temp.name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm_temp,
    aws_security_group_rule.ssm_temp_https
  ]

  tags = {
    Name = "bank-ssm-temp"
  }
}

output "ssm_instance_id" {
  value = aws_instance.ssm_temp.id
}

output "ssm_proxy_endpoint" {
  value = module.rds_proxy.proxy_endpoint
}