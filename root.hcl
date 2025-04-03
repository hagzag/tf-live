locals {
  region  = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  env     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  proj    = read_terragrunt_config(find_in_parent_folders("proj.hcl"))
  account = read_terragrunt_config(find_in_parent_folders("account.hcl"))
}

inputs = merge(
  local.account.locals,
  local.region.locals,
  local.env.locals
)

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    # WIRE: Replace with your actual S3 state bucket name
    bucket       = "your-terraform-state-bucket"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    # WIRE: Set to the region where your state bucket lives
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
    # dynamodb_table = "terraform-locks"  # optional: uncomment to add DynamoDB locking
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.region.locals.aws_region}"
  allowed_account_ids = ["${local.account.locals.account_id}"]

  assume_role {
    role_arn     = "arn:aws:iam::${local.account.locals.account_id}:role/TerraformAutomationRole"
    session_name = "Terraform-${local.account.locals.account_id}" 
  }
}
EOF
}
