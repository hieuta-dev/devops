resource "aws_db_instance" "postgres" {
  identifier = var.name
  db_name    = var.replicate_source_db == null && var.snapshot_identifier == null ? var.name : null

  engine         = var.replicate_source_db == null && var.snapshot_identifier == null ? "postgres" : null
  engine_version = var.replicate_source_db == null && var.snapshot_identifier == null ? var.postgres_version : null

  instance_class    = var.instance_class
  allocated_storage = var.replicate_source_db == null && var.snapshot_identifier == null ? var.allocated_storage : null

  username = var.username
  password = var.password

  apply_immediately         = var.apply_immediately
  skip_final_snapshot       = var.backup_retention_period == 0
  final_snapshot_identifier = "${var.name}-final-snapshot-${random_pet.final_snapshot_id.id}"
  snapshot_identifier       = var.snapshot_identifier
  backup_retention_period   = var.backup_retention_period
  backup_window             = var.backup_window

  db_subnet_group_name   = one(aws_db_subnet_group.postgres[*].name)
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = true

  replicate_source_db = var.replicate_source_db
}

resource "aws_db_subnet_group" "postgres" {
  count = var.vpc_config == null ? 0 : 1

  name       = "${var.name}-db-subnets"
  subnet_ids = var.vpc_config.subnet_ids
}

resource "aws_security_group" "db" {
  name   = var.name
  vpc_id = var.vpc_config == null ? null : var.vpc_config.vpc_id

  ingress {
    description = "Allow external PostgreSQL access"
    protocol    = "tcp"
    from_port   = 5432
    to_port     = 5432
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "random_pet" "final_snapshot_id" {}
