locals {
  # ── Demo values — replace with your real org/domain before production use ──
  root_domain_name    = "example.com"
  github_org          = "example-org"
  github_repositories = ["${local.github_org}/*"]

  # Module source: versioned Terraform module library
  # See: https://github.com/hagzag/tf-modules
  modules_repo = "https://github.com/hagzag/tf-modules"
  modules_tag  = "v1.0.3"

  gitlab_owner = "example-group"
  gitlab_repos = [
    "${local.gitlab_owner}/*",
  ]

  eks_admins = [
    "admin@example.com",
  ]

  # Resource tags applied to everything this project creates
  project_tags = {
    "Terraform"   = "true"
    "Project"     = "tf-live-demo"
    "ManagedBy"   = "terragrunt"
    "CostCenter"  = "CC-0000"
  }
}
