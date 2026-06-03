variable "aws_region"          { type = string; default = "ap-south-1" }
variable "project_name"        { type = string; default = "gitops-eks" }
variable "environment"         { type = string }
variable "vpc_cidr"            { type = string; default = "10.0.0.0/16" }
variable "eks_cluster_version" { type = string; default = "1.29" }
variable "node_instance_type"  { type = string; default = "t3.medium" }
variable "desired_nodes"       { type = number; default = 2 }
variable "min_nodes"           { type = number; default = 1 }
variable "max_nodes"           { type = number; default = 5 }
