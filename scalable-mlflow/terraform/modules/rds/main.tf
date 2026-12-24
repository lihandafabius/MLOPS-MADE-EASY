# Firewall: only the cluster can reach the database
resource "aws_security_group" "rds" {
  name   = "${var.environment}-${var.project_name}-rds"
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "postgres" {
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = var.cluster_security_group_id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "7.2.2"

  identifier = "${var.environment}-${var.project_name}-db"

  engine               = "postgres"
  engine_version       = "17"
  family               = "postgres17"
  major_engine_version = "17"
  instance_class       = "db.t4g.micro"
  allocated_storage    = 20

  db_name  = "mlflow"
  username = "mlflow"
  port     = 5432
  manage_master_user_password = true # AWS keeps the password in Secrets Manager

  create_db_subnet_group    = true
  subnet_ids                = var.private_subnet_ids
  vpc_security_group_ids    = [aws_security_group.rds.id]
  create_db_option_group    = false

  multi_az            = var.environment == "prod"
  deletion_protection = var.environment == "prod"
  skip_final_snapshot = var.environment != "prod"
}