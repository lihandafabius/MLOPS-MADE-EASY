data "aws_availability_zones" "azs" {}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.6.1"

  name            = "${var.project_name}_vpc"
  cidr            = var.vpc_cidr_block
  private_subnets = var.private_subnet_cidr_blocks
  public_subnets  = var.public_subnet_cidr_blocks
  azs             = data.aws_availability_zones.azs.names

  enable_nat_gateway   = true
  single_nat_gateway = var.environment != "prod"   # One shared NAT Gateway in dev/preprod to save cost; one per AZ in prod for availability
  enable_dns_hostnames = true

  tags = {
    "kubernetes.io/cluster/${var.environment}-${var.project_name}-eks-cluster" = "shared"
  }

  public_subnet_tags = {
    "kubernetes.io/cluster/${var.environment}-${var.project_name}-eks-cluster" = "shared"
    "kubernetes.io/role/elb"                                                       = 1
  }

  private_subnet_tags = {
    "kubernetes.io/cluster/${var.environment}-${var.project_name}-eks-cluster" = "shared"
    "kubernetes.io/role/internal-elb"                                              = 1

  }
}