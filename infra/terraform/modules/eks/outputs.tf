
output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "cluster_arn" {
  description = "EKS cluster ARN."
  value       = aws_eks_cluster.this.arn
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_version" {
  description = "EKS Kubernetes version."
  value       = aws_eks_cluster.this.version
}

output "node_group_name" {
  description = "Original EKS managed node group name."
  value       = aws_eks_node_group.this.node_group_name
}

output "free_node_group_name" {
  description = "Free Tier eligible EKS managed node group name."
  value       = aws_eks_node_group.free.node_group_name
}
