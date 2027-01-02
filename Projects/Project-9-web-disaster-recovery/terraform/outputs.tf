output "vpc_id" {
  description = "Project VPC ID"
  value       = module.network.vpc_id
}

output "gateway_public_ip" {
  description = "Public IP of the Nginx gateway"
  value       = module.gateway.public_ip
}

output "gateway_private_ip" {
  description = "Private IP of the Nginx gateway"
  value       = module.gateway.private_ip
}

output "backend_private_ips" {
  description = "Private IP addresses of both backends"
  value       = module.backends.private_ips
}

output "backup_bucket_name" {
  description = "Private S3 application backup bucket"
  value       = module.backup_bucket.bucket_name
}
