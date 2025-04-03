locals {
  env_name = basename(get_terragrunt_dir())

  vpc_cidr = "10.2.0.0/16"

  # Optional: pin a different module version per environment
  # modules_tag = "v1.0.5"  # falls back to proj.hcl modules_tag if unset

  environment_tags = {
    "environment" = local.env_name
  }
}
