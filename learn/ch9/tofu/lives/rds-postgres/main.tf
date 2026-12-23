provider "aws" {
  region = "ap-southeast-2"
}
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

}

locals {
  vpc_id            = data.aws_vpc.default.id
  public_subnet_ids = data.aws_subnets.default.ids
}

module "rds_postgres" {
  source = "../../modules/rds-postgres"

  name                    = "bank"
  instance_class          = "db.t4g.micro"
  username                = var.username
  password                = var.password
  postgres_version        = "16.16"
  backup_retention_period = 14
  backup_window           = "04:00-05:00"
  vpc_config = {
    subnet_ids = local.public_subnet_ids
    vpc_id = local.vpc_id
  }
}

module "rds_postgres_replica" {
  source = "../../modules/rds-postgres"

  name                    = "bank-replicas"
  instance_class          = "db.t4g.micro"
  replicate_source_db = module.rds_postgres.arn

  vpc_config = {
    subnet_ids = local.public_subnet_ids
    vpc_id = local.vpc_id
  }
}

module "app" {
  source = "../../modules/lambda"

  name        = "lambda-rds-app"
  vpc_id      = local.vpc_id
  subnet_ids  = local.public_subnet_ids
  src_dir     = "${path.module}/src"
  handler     = "app.handler"
  runtime     = "nodejs20.x"
  timeout = 200
  memory_size = 128

  environment_variables = {
    NODE_ENV    = "production"
    DB_NAME     = module.rds_postgres_replica.db_name
    DB_HOST     = module.rds_postgres_replica.hostname
    DB_PORT     = module.rds_postgres_replica.port
    DB_USERNAME = var.username
    DB_PASSWORD = var.password
    DB_QUERY_TIMEOUT = 200
  }

  create_url = true
}








