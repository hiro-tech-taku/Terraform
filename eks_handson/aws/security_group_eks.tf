resource "aws_security_group" "eks_cluster" {
  name        = "${local.name_prefix}_eks_cluster_sg_${local.name_suffix}"
  description = "EKS control plane additional security group"
  vpc_id      = aws_vpc.this.id

  tags = {
    Name = "${local.name_prefix}_eks_cluster_sg_${local.name_suffix}"
  }
}

resource "aws_vpc_security_group_ingress_rule" "cluster_ingress_https" {
  description       = "Allow VPC internal clients to reach the Kubernetes API"
  security_group_id = aws_security_group.eks_cluster.id
  cidr_ipv4         = aws_vpc.this.cidr_block
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "cluster_egress_all" {
  description       = "Allow all outbound traffic"
  security_group_id = aws_security_group.eks_cluster.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}