# Web Server Security Group
resource "aws_security_group" "web" {
  name        = "TerraformAssignment-WebSG"
  description = "Allow HTTP traffic to web servers"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "TerraformAssignment-WebSG"
  }
}

# Database Security Group
resource "aws_security_group" "database" {
  name        = "TerraformAssignment-DatabaseSG"
  description = "Allow MySQL traffic from web servers"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow MySQL from web servers"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  tags = {
    Name = "TerraformAssignment-DatabaseSG"
  }
}

# Load Balancer Security Group
resource "aws_security_group" "alb" {
  name        = "TerraformAssignment-ALBSG"
  description = "Allow HTTP traffic to load balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description     = "Allow HTTP to web servers"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  tags = {
    Name = "TerraformAssignment-ALBSG"
  }
}