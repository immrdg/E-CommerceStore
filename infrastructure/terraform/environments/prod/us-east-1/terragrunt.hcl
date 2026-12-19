include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infrastructure/terraform/modules/app-stack"
}

inputs = {
  name               = "ecommerce-prod"
  vpc_cidr           = "10.1.0.0/16"
  public_subnet_cidr = "10.1.1.0/24"
  instance_type      = "t3.medium"
  image_tag          = "latest"
  # dockerhub_user   = "<your-dockerhub-user>"  # or: export TF_VAR_dockerhub_user=...
  # ssh_cidr         = "1.2.3.4/32"
  tags = {
    Project     = "ecommerce"
    Environment = "prod"
  }
}
