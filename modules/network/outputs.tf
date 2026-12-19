output "vpc_id" {
  value       = aws_vpc.main.id
  description = "VPC の ID"
}

output "vpc_cidr" {
  value       = aws_vpc.main.cidr_block
  description = "VPC の CIDR ブロック"
}

output "public_subnet_id" {
  value       = aws_subnet.public.id
  description = "パブリックサブネットの ID"
}

output "public_subnet_cidr" {
  value       = aws_subnet.public.cidr_block
  description = "パブリックサブネットの CIDR ブロック"
}

output "internet_gateway_id" {
  value       = aws_internet_gateway.main.id
  description = "インターネットゲートウェイの ID"
}
