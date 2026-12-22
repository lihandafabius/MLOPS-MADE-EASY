module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.24.1"

  name               = "${var.environment}-${var.application_name}-eks-cluster"
  kubernetes_version = "1.36"

  subnet_ids = var.private_subnet_ids
  vpc_id     = var.vpc_id

  endpoint_public_access = true

  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
    aws-ebs-csi-driver = {
      before_compute = true
      pod_identity_association = [
        {
          role_arn        = var.ebs_csi_role_arn
          service_account = "ebs-csi-controller-sa"
        }
      ]
    }

  }

  fargate_profiles = {
    fargate_profile = {
      selectors = [
        {
          namespace = "mlflow"
        }
      ]
    }
  }

  tags = {
    environment = var.environment
    application = var.application_name
  }


}