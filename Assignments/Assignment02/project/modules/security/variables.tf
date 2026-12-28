variable "vpc_id" {
  description = "ID of the VPC for security groups"
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix for resource tags"
  type        = string
}

variable "my_ip" {
  description = "Public IPv4 address allowed for SSH access"
  type        = string
}
