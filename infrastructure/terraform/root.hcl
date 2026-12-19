# Shared Terragrunt config included by every environment/region.
locals {
  # environments/<env>/<region>
  parts       = split("/", path_relative_to_include())
  environment = local.parts[1]
  region      = local.parts[2]
  project     = "ecommerce"
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOT
    provider "aws" {
      region = "${local.region}"
      default_tags {
        tags = {
          Project     = "${local.project}"
          Environment = "${local.environment}"
          ManagedBy   = "terragrunt"
        }
      }
    }
  EOT
}

# For team use, switch to remote state (S3 + DynamoDB lock):
# remote_state {
#   backend = "s3"
#   generate = { path = "backend.tf", if_exists = "overwrite_terragrunt" }
#   config = {
#     bucket         = "<state-bucket>"
#     key            = "${path_relative_to_include()}/terraform.tfstate"
#     region         = local.region
#     dynamodb_table = "<lock-table>"
#   }
# }
