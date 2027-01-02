variable "aws_region" {
  description = "AWS region for Project 9"
  type        = string
}

variable "project_name" {
  description = "Project resource naming prefix"
  type        = string
  default     = "project9"
}

variable "vpc_cidr" {
  description = "CIDR range for the project VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR range for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the subnet"
  type        = string
}

variable "admin_cidr" {
  description = "Administrator public IP in CIDR notation"
  type        = string
}

variable "bucket_name" {
  description = "Globally unique private S3 backup bucket name"
  type        = string
}

variable "key_name" {
  description = "AWS EC2 key pair name"
  type        = string
}

variable "public_key_path" {
  description = "Local path to the SSH public key"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for gateway and backends"
  type        = string
  default     = "t3.micro"
}
