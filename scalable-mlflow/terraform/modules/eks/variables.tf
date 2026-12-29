variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "environment" {
  description = "The environment for the EKS cluster (e.g., dev, preprod, prod)."
  type        = string
}

variable "project_name" {
  description = "The name of the project for tagging purposes."
  type        = string
}
