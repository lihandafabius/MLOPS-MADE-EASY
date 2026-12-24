data "aws_caller_identity" "current" {}

module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  # Bucket names are globally unique, so include the account ID
  bucket = "${var.environment}-${var.project_name}-artifacts-${data.aws_caller_identity.current.account_id}"

  versioning    = { enabled = true }
  force_destroy = var.environment != "prod" # lets destroy delete a non-empty bucket
}