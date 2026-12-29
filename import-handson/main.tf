provider "aws" {
  region = "ap-northeast-1"
}

# import {
#   id = "vpc-04f31dafb7016ff68"
#   to = aws_vpc.imported_vpc
# }

# resource "aws_vpc" "imported_vpc" {
#   assign_generated_ipv6_cidr_block     = false
#   cidr_block                           = "172.31.0.0/16"
#   enable_dns_hostnames                 = true
#   enable_dns_support                   = true
#   enable_network_address_usage_metrics = false
# #   id                                   = "vpc-04f31dafb7016ff68"
#   instance_tenancy                     = "default"
#   ipv4_ipam_pool_id                    = null
#   ipv4_netmask_length                  = null
#   tags                                 = {Name = "handson-vpc"}
# }