# Retrieve the latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Web Server 1
resource "aws_instance" "web1" {
  ami                    = data.aws_ssm_parameter.amazon_linux.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public1.id
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = file("${path.module}/userdata.sh")

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = var.instance1_name
  }

  depends_on = [
    aws_route_table_association.public1
  ]
}

# Web Server 2
resource "aws_instance" "web2" {
  ami                    = data.aws_ssm_parameter.amazon_linux.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public2.id
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = file("${path.module}/userdata.sh")

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = var.instance2_name
  }

  depends_on = [
    aws_route_table_association.public2
  ]
}