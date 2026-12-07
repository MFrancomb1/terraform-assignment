# Database Subnet Group
resource "aws_db_subnet_group" "main" {
  name = "terraform-assignment-db-subnet-group"

  subnet_ids = [
    aws_subnet.private1.id,
    aws_subnet.private2.id
  ]

  tags = {
    Name = "TerraformAssignment-DBSubnetGroup"
  }
}

# RDS MySQL Instance
resource "aws_db_instance" "main" {
  identifier        = "terraform-assignment-db"
  engine            = "mysql"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "assignmentdb"
  username = "dbadmin"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]

  publicly_accessible = false
  multi_az            = false

  skip_final_snapshot      = true
  deletion_protection      = false
  backup_retention_period  = 0
  delete_automated_backups = true

  tags = {
    Name = "TerraformAssignment-Database"
  }
}