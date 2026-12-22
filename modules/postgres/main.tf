# One RDS PostgreSQL instance in the platform's private subnets.
variable "identifier" {
  description = "The instance's name; it is also the first label of its endpoint."
  type        = string
}

variable "database_name" {
  type = string
}

variable "instance_class" {
  type    = string
  default = "db.r6g.large"
}

variable "engine_version" {
  type    = string
  default = "16.4"
}

variable "subnet_ids" {
  type = list(string)
}

variable "vpc_security_group_ids" {
  type = list(string)
}

resource "aws_db_subnet_group" "this" {
  name       = var.identifier
  subnet_ids = var.subnet_ids
}

resource "aws_db_instance" "this" {
  identifier                  = var.identifier
  engine                      = "postgres"
  engine_version              = var.engine_version
  instance_class              = var.instance_class
  db_name                     = var.database_name
  allocated_storage           = 100
  max_allocated_storage       = 500
  storage_encrypted           = true
  multi_az                    = true
  username                    = "larkspan_admin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.this.name
  vpc_security_group_ids      = var.vpc_security_group_ids
  backup_retention_period     = 14
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "${var.identifier}-final"
}

output "address" {
  value = aws_db_instance.this.address
}
