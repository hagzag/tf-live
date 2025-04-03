variable "accounts" {
  description = "Map of account configurations: profile, region, account_id, alias."
  type = map(object({
    profile    = string
    region     = string
    account_id = string
    alias      = string
  }))
}

variable "mgmt_role_name" {
  description = "Name of the TerraformAutomationRole created in the mgmt account."
  type        = string
  default     = "TerraformAutomationRole"
}

variable "assumed_role_name" {
  description = "Name of the TerraformAutomationRole created in each target account."
  type        = string
  default     = "TerraformAutomationRole"
}

variable "sso_role_prefix" {
  description = "Name prefix used to discover SSO AdministratorAccess roles in the mgmt account."
  type        = string
  default     = "AWSReservedSSO_AdministratorAccess"
}
