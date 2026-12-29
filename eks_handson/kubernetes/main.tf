terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.79"
    }
  }
  backend "s3" {
    bucket = "eks-terraform-demo-hirose"
    key = "dev-eks/kubernetes.tfstate"
    region = "ap-northeast-1"
    encrypt = true
    use_lockfile = false
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project = "eks-terraform-demo"
      Executor = var.executor_name
      ManagedBy = "terraform"
      Owner = var.owner
    }
  }
  
}

locals {
  name_suffix = "demo"
  name_prefix = var.executor_name
}

data "aws_eks_cluster" "this" {
  name = "${local.name_prefix}_eks_${local.name_suffix}"
  
}