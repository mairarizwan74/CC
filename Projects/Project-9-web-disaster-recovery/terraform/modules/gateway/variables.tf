variable "project_name" {
  description = "Project name used for resource tags"
  type        = string
}

variable "ami_id" {
  description = "Ubuntu AMI ID for the gateway"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the gateway"
  type        = string
}

variable "subnet_id" {
  description = "Public subnet ID"
  type        = string
}

variable "security_group_id" {
  description = "Gateway security group ID"
  type        = string
}

variable "key_name" {
  description = "EC2 SSH key pair name"
  type        = string
}
