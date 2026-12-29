output "metrics_server_addon_version" {
  description = "EKS metrics-server add-onのバージョン"
  value       = aws_eks_addon.metrics_server.addon_version
}



