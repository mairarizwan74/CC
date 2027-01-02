variable "project_name" {
  description = "Project name used in AWS resource tags"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR range for the project VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR range for the public subnet"
  type        = string
}

variable "availability_zone" {
  description = "AWS availability zone for the public subnet"
  type        = string
}

variable "admin_cidr" {
  description = "Administrator public IP in CIDR notation for SSH access"
  type        = string
}
