variable "project_name" {
  description = "Project name used for resource tags"
  type        = string
}

variable "ami_id" {
  description = "Ubuntu AMI ID for backend instances"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for backend instances"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for backend instances"
  type        = string
}

variable "security_group_id" {
  description = "Backend security group ID"
  type        = string
}

variable "key_name" {
  description = "EC2 SSH key pair name"
  type        = string
}
