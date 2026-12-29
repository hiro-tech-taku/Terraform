resource "aws_eks_addon" "metrics_server" {
  cluster_name = data.aws_eks_cluster.this.name
  addon_name   = "metrics-server"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"
}