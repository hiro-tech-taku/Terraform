variable "environment" {
  type        = string
  description = "環境名 (dev, stg, prod)"
  
  validation {
    condition     = contains(["dev", "stg", "prod"], var.environment)
    error_message = "environment は dev, stg, prod のいずれかである必要があります。"
  }
}


variable "s3_bucket_name" {
  type        = string
  description = "S3 バケット名（グローバルに一意である必要があります。例: terraform-hands-on-20261220-dev）"
  
  validation {
    condition     = length(var.s3_bucket_name) >= 3 && length(var.s3_bucket_name) <= 63
    error_message = "s3_bucket_name は 3 文字以上 63 文字以下である必要があります。"
  }
}

variable "enable_versioning" {
  type        = bool
  description = "S3 バケットのバージョニングを有効化するか（true または false）"
}
