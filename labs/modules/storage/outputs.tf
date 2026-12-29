output "s3_bucket_id" {
  value       = aws_s3_bucket.learning.id
  description = "S3 バケット ID"
}

output "s3_bucket_arn" {
  value       = aws_s3_bucket.learning.arn
  description = "S3 バケット ARN"
}

output "s3_bucket_region" {
  value       = aws_s3_bucket.learning.region
  description = "S3 バケットが配置されているリージョン"
}
