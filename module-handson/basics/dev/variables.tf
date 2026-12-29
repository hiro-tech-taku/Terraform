variable "aws_region" {
  type        = string
  description = "AWS リージョン（例: ap-northeast-1）"
}

variable "aws_profile" {
  type        = string
  description = "AWS CLI 名前付きプロファイル（例: terraform）"
}

variable "environment" {
  type        = string
  description = "環境名 (dev, stg, prod)"
  
  validation {
    condition     = contains(["dev", "stg", "prod"], var.environment)
    error_message = "environment は dev, stg, prod のいずれかである必要があります。"
  }
}

variable "common_tags" {
  type        = map(string)
  description = "すべてのリソースに付与する共通タグ（ManagedBy と Project は必須）"
  
  validation {
    condition     = contains(keys(var.common_tags), "ManagedBy") && contains(keys(var.common_tags), "Project")
    error_message = "common_tags には ManagedBy と Project キーが必須です。"
  }
}

variable "vpc_cidr" {
  type        = string
  description = "VPC の CIDR ブロック（例: 10.0.0.0/16）"
  
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr は有効な CIDR ブロック形式である必要があります。"
  }
}

variable "enable_dns_hostnames" {
  type        = bool
  description = "VPC で DNS ホスト名を有効化するか（true または false）"
}

variable "subnet_cidr" {
  type        = string
  description = "パブリックサブネットの CIDR ブロック（例: 10.0.1.0/24、VPC CIDR 内である必要があります）"
  
  validation {
    condition     = can(cidrhost(var.subnet_cidr, 0))
    error_message = "subnet_cidr は有効な CIDR ブロック形式である必要があります。"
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
