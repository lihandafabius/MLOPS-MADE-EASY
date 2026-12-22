variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "environment" {
  description = "The environment for the EKS cluster (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "application_name" {
  description = "The name of the application for tagging purposes."
  type        = string
  default     = "mlflow-server"
}

variable "ebs_csi_role_arn" {
  description = "The ARN of the IAM role for the EBS CSI driver."
  type        = string
}