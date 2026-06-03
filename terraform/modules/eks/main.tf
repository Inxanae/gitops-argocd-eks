# EKS module - Author: Vignesh V
resource "aws_eks_cluster" "main" {
  name     = "${var.project_name}-${var.environment}"
  role_arn = var.eks_role_arn
  version  = var.cluster_version
  vpc_config {
    subnet_ids              = var.private_subnets
    endpoint_private_access = true
    endpoint_public_access  = true
  }
}

resource "aws_eks_node_group" "workers" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.project_name}-workers"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.private_subnets
  instance_types  = [var.node_instance_type]
  scaling_config {
    desired_size = var.desired_nodes
    min_size     = var.min_nodes
    max_size     = var.max_nodes
  }
  update_config { max_unavailable = 1 }
  labels = { role = "worker", environment = var.environment }
}

variable "project_name" {}; variable "environment" {}; variable "vpc_id" {}
variable "private_subnets" { type = list(string) }
variable "cluster_version" {}; variable "node_instance_type" {}
variable "desired_nodes" {}; variable "min_nodes" {}; variable "max_nodes" {}
variable "eks_role_arn" {}; variable "node_role_arn" {}
output "cluster_name"     { value = aws_eks_cluster.main.name }
output "cluster_endpoint" { value = aws_eks_cluster.main.endpoint }
