variable "executor_name" {
  description = "Terraform実行者名。リソース名のprefixとして使用します"
  type        = string
  default     = "ci"
}

variable "owner" {
  description = "全リソースに付与するOwnerタグの値"
  type        = string
  default     = "ci@gmail.com"
}

variable "aws_region" {
  description = "リソース作成用のリージョン"
  type        = string
  default     = "ap-northeast-1"
}

variable "vpc_cidr" {
  description = "VPC CIDRブロック"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "利用するAZ（EKSには2つ以上必要です）"
  type        = list(string)
  default     = ["ap-northeast-1a", "ap-northeast-1c"]

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "EKSクラスターには2つ以上のAvailability Zoneが必要です。"
  }
}

variable "public_subnet_cidrs" {
  description = "パブリックサブネットのCIDR"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.availability_zones)
    error_message = "public_subnet_cidrs の要素数は availability_zones と同じにしてください。"
  }
}

variable "private_subnet_cidrs" {
  description = "プライベートサブネットのCIDR"
  type        = list(string)
  default     = ["10.0.4.0/24", "10.0.5.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) == length(var.availability_zones)
    error_message = "private_subnet_cidrs の要素数は availability_zones と同じにしてください。"
  }
}

variable "kubernetes_version" {
  description = "EKS Kubernetesバージョン（nullの場合はAWSのデフォルト）"
  type        = string
  default     = null
}

variable "shared_iam_role_arn" {
  description = "EKS Access Entryでクラスター管理者権限を付与するIAMロールARN"
  type        = string
  default     = ""
}

# variable "bootstrap_stack_name" {
#   description = "GitHub ActionsロールとS3バックエンドを作成したCloudFormationスタック名"
#   type        = string
#   default     = "eks-github-actions-deploy-role-s3"
# }
