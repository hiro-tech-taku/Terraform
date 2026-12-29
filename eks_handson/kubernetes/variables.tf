variable "executor_name" {
  description = "Teraformを実行する担当者名"
  type = string
  default = "ci"
  
}

variable "owner" {
  description = "全リソースに付与するOwnerタグの値"
  type = string
  default = "ci@gmail.com"
  
}

variable "aws_region" {
  description = "EKSクラスターがあるAWSリージョン"
  type        = string
  default     = "ap-northeast-1"
}