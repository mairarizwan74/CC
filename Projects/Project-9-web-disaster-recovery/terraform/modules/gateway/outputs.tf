output "instance_id" {
  description = "Gateway EC2 instance ID"
  value       = aws_instance.gateway.id
}

output "public_ip" {
  description = "Gateway public IP address"
  value       = aws_instance.gateway.public_ip
}

output "private_ip" {
  description = "Gateway private IP address"
  value       = aws_instance.gateway.private_ip
}
