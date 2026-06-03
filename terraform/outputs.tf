output "eks_cluster_name"     { value = module.eks.cluster_name }
output "eks_cluster_endpoint" { value = module.eks.cluster_endpoint }
output "vpc_id"               { value = module.vpc.vpc_id }
output "kubeconfig_command"   { value = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.aws_region}" }
