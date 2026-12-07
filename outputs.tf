output "instance1_public_ip" {
  description = "Public IP address of the first web server"
  value       = aws_instance.web1.public_ip
}

output "instance2_public_ip" {
  description = "Public IP address of the second web server"
  value       = aws_instance.web2.public_ip
}

output "rds_endpoint" {
  description = "Endpoint of the RDS MySQL database"
  value       = aws_db_instance.main.endpoint
}

output "load_balancer_endpoint" {
  description = "DNS endpoint of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}