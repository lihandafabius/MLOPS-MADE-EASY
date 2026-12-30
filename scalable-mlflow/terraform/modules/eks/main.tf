module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.24.1"

  name               = "${var.environment}-${var.project_name}-eks-cluster"
  kubernetes_version = "1.36"

  subnet_ids = var.private_subnet_ids
  vpc_id     = var.vpc_id

  endpoint_public_access = true

  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns = {
      configuration_values = jsonencode({ computeType = "Fargate" })
    }
    metrics-server = {}
  }

  fargate_profiles = {
    kube-system = {
      selectors = [{ namespace = "kube-system" }]
    }
    mlflow = {
      selectors = [{ namespace = "mlflow" }]
    }
    nginx-ingress = {
      selectors = [{ namespace = "nginx-ingress" }]
    }
  }

  tags = {
    environment = var.environment
    application = var.project_name
  }


}