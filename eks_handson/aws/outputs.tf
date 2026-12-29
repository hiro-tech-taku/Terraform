output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "public subnet ID"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "private subnet ID"
  value       = aws_subnet.private[*].id
}

output "eks_cluster_name" {
  description = "EKSクラスター名"
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "EKS APIエンドポイント"
  value       = aws_eks_cluster.this.endpoint
}
