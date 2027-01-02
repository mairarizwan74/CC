output "vpc_id" {
  description = "ID of the project VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "gateway_security_group_id" {
  description = "Security group ID for the Nginx gateway"
  value       = aws_security_group.gateway.id
}

output "backend_security_group_id" {
  description = "Security group ID for the backend instances"
  value       = aws_security_group.backends.id
}
