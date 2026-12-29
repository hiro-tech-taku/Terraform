# このファイルは、Module 呼び出しや主要な構成の入口として使用します。
# Phase 1 では、このファイル内に、または別ファイルに直接リソース定義を記載します。
#
# 現在の構成：
# - network.tf: VPC、Subnet、Internet Gateway、Route Table
# - storage.tf: S3 バケット
#
# 各リソースの詳細は各ファイルを参照してください。

module "network" {
  source = "../../modules/network"

  vpc_cidr = var.vpc_cidr
  enable_dns_hostnames = var.enable_dns_hostnames
  environment = var.environment
  subnet_cidr = var.subnet_cidr
}

module "storage" {
  source = "../../modules/storage"

  s3_bucket_name = var.s3_bucket_name
  environment = var.environment
  enable_versioning = var.enable_versioning
}