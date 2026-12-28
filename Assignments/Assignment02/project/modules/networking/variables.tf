variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "default_route_table_id" {
  description = "ID of the VPC main route table"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet"
  type        = string
}

variable "subnet_cidr_block" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix for resource tags"
  type        = string
}
