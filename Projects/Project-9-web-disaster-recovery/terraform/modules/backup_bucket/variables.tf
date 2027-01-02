variable "project_name" {
  description = "Project name used for resource tags"
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for application backups"
  type        = string
}
