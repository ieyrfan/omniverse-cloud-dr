resource "aws_db_subnet_group" "main" {
  name       = "${var.environment}-db-subnet-group"
  subnet_ids = [aws_subnet.public.id, aws_subnet.public_2.id]

  tags = {
    Name = "${var.environment}-db-subnet-group"
  }
}

resource "aws_security_group" "db_sg" {
  name        = "${var.environment}-db-sg"
  description = "Allow inbound traffic from web servers"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }
}

# Primary RDS Instance
resource "aws_db_instance" "primary" {
  identifier             = "${var.environment}-primary-db"
  allocated_storage      = 20
  engine                 = "postgres"
  engine_version         = "14"
  instance_class         = "db.t3.micro"
  db_name                = "portfoliodb"
  username               = "admin"
  manage_master_user_password = true # RDS generates the password and stores it in Secrets Manager
  parameter_group_name   = "default.postgres14"
  skip_final_snapshot    = true
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  backup_retention_period = 7 # Required to enable Read Replicas

  tags = {
    Backup = "true"
  }
}

# Cross-Region Read Replica (Disaster Recovery Database)
resource "aws_db_instance" "dr_replica" {
  provider               = aws.dr
  identifier             = "${var.environment}-dr-replica"
  replicate_source_db    = aws_db_instance.primary.arn
  instance_class         = "db.t3.micro"
  skip_final_snapshot    = true
  # In a complete setup, we would add DB Subnet Groups for the DR region here
}
