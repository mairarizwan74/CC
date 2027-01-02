output "bucket_name" {
  description = "Name of the private backup bucket"
  value       = aws_s3_bucket.backup.id
}

output "bucket_arn" {
  description = "ARN of the private backup bucket"
  value       = aws_s3_bucket.backup.arn
}
