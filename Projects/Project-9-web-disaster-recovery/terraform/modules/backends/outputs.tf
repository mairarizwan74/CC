output "instance_ids" {
  description = "IDs of the two backend EC2 instances"
  value       = aws_instance.backend[*].id
}

output "private_ips" {
  description = "Private IP addresses of backend instances"
  value       = aws_instance.backend[*].private_ip
}

output "public_ips" {
  description = "Public IP addresses of backend instances"
  value       = aws_instance.backend[*].public_ip
}
