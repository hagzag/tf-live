# main.tf — Cross-account IAM role setup for Terraform automation.
#
# This file creates:
#   1. TerraformAutomationRole in the mgmt account — trusts SSO admin roles + OIDC role
#   2. TerraformAutomationRole in each target account (dev, prod) — trusts the mgmt account root
#
# The generated roles.tf (written by terragrunt.hcl) handles target-account roles.
# This file handles the mgmt account role and the SSO trust discovery.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Discover SSO AdministratorAccess roles in the mgmt account so they can assume
# TerraformAutomationRole without needing to hardcode ARNs.
data "aws_iam_roles" "sso_admins" {
  provider    = aws.mgmt
  name_regex  = "${var.sso_role_prefix}.*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

output "sso_admin_role_arns" {
  description = "ARNs of discovered SSO AdministratorAccess roles in the mgmt account"
  value       = data.aws_iam_roles.sso_admins.arns
}

locals {
  # ARNs of TerraformAutomationRole in every non-mgmt account
  target_role_arns = [
    for k, v in var.accounts : "arn:aws:iam::${v.account_id}:role/${var.mgmt_role_name}"
    if k != "mgmt"
  ]
}

# Permissions policy: allows the mgmt role to assume roles in dev/prod
data "aws_iam_policy_document" "mgmt_permissions" {
  provider = aws.mgmt
  statement {
    actions   = ["sts:AssumeRole"]
    resources = local.target_role_arns
  }
}

# Trust policy: who can assume the mgmt TerraformAutomationRole
data "aws_iam_policy_document" "mgmt_trust" {
  provider = aws.mgmt
  statement {
    actions = ["sts:AssumeRole", "sts:AssumeRoleWithWebIdentity"]
    principals {
      type = "AWS"
      identifiers = concat(
        ["arn:aws:iam::${var.accounts["mgmt"].account_id}:root"],
        tolist(data.aws_iam_roles.sso_admins.arns)
      )
    }
  }
}

resource "aws_iam_policy" "mgmt_permissions" {
  provider = aws.mgmt
  name     = "${var.mgmt_role_name}Permissions"
  policy   = data.aws_iam_policy_document.mgmt_permissions.json
}

resource "aws_iam_role" "mgmt_automation" {
  provider           = aws.mgmt
  name               = var.mgmt_role_name
  assume_role_policy = data.aws_iam_policy_document.mgmt_trust.json
}

resource "aws_iam_role_policy_attachment" "mgmt_permissions_attach" {
  provider   = aws.mgmt
  role       = aws_iam_role.mgmt_automation.name
  policy_arn = aws_iam_policy.mgmt_permissions.arn
}

# Attach AdministratorAccess to the mgmt role so it can manage OIDC + IAM resources
data "aws_iam_policy" "admin" {
  provider = aws.mgmt
  name     = "AdministratorAccess"
}

resource "aws_iam_role_policy_attachment" "mgmt_admin_attach" {
  provider   = aws.mgmt
  role       = aws_iam_role.mgmt_automation.name
  policy_arn = data.aws_iam_policy.admin.arn
}
