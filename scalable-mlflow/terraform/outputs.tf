output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnets
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "mlflow_role_arn" { value = aws_iam_role.mlflow.arn }
output "artifact_bucket" { value = module.s3.bucket_name }

output "db_host" { value = module.rds.address }
output "db_secret_arn" { value = module.rds.secret_arn }