# AWS 設定
aws_region  = "ap-northeast-1"
aws_profile = "terraform"
environment = "dev"

# ネットワーク設定
vpc_cidr                = "10.0.0.0/16"
enable_dns_hostnames    = true
subnet_cidr             = "10.0.1.0/24"

# ストレージ設定
# S3 バケット名は、全 AWS アカウント全リージョンで一意である必要があります。
# 以下は例です。実際の値に変更してください。
s3_bucket_name          = "terraform-hands-on-20261220-dev"

# S3 バージョニング
enable_versioning       = false

# 共通タグ（ManagedBy と Project は必須）
common_tags = {
  ManagedBy = "Terraform"
  Project   = "terraform-hands-on"
}

