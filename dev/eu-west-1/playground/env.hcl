locals {
  env_name = basename(get_terragrunt_dir())

  vpc_cidr = "10.3.0.0/16"

  environment_tags = {
    "environment" = local.env_name
  }
}
