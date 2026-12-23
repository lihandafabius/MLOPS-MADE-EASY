variable "vpc_cidr_block" {
  type = string
}
variable "private_subnet_cidr_blocks" {
  type = list(string)
}
variable "public_subnet_cidr_blocks" {
  type = list(string)
}

variable "project_name" {
  description = "The name of the project for tagging purposes."
  type        = string
  default     = "mlflow"
}

variable "environment" {
  description = "The environment for the EKS cluster (e.g., dev, preprod, prod)."
  type        = string
}