
variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "ap-southeast-1"
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet"
  type        = string
  default     = "ap-southeast-1a"
}

variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "Enter a valid VPC CIDR block."
  }
}

variable "subnet_cidr_block" {
  description = "CIDR block for the public subnet"
  type        = string

  validation {
    condition = (
      can(cidrhost(var.subnet_cidr_block, 0)) &&
      can(cidrhost(var.vpc_cidr_block, 0)) &&
      cidrsubnet(var.vpc_cidr_block, 8, 10) == var.subnet_cidr_block
    )

    error_message = "Subnet CIDR must be valid and match the expected subnet inside the VPC."
  }
}

variable "env_prefix" {
  description = "Unique prefix for assignment resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "public_key" {
  description = "Path to the SSH public key"
  type        = string
}

variable "backend_servers" {
  description = "Configuration for three Apache backend servers"

  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))

  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      toset([for server in var.backend_servers : server.name]) ==
      toset(["web-1", "web-2", "web-3"])
    )

    error_message = "Exactly three backends are required: web-1, web-2, and web-3."
  }
}

