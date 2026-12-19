variable "environment" {
  type        = string
  description = "環境名 (dev, stg, prod)"
  
  validation {
    condition     = contains(["dev", "stg", "prod"], var.environment)
    error_message = "environment は dev, stg, prod のいずれかである必要があります。"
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
