

output "state_bucket_name" {
  description = "The name of the s3 bucket"
  value       = aws_s3_bucket.state.id
}