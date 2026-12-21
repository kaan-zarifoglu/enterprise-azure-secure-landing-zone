variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the dedicated lab."
  type        = string
}

variable "subscription_id" {
  description = "Target Azure subscription ID; confirm scope before planning."
  type        = string
}

variable "location" {
  description = "Approved Azure region for regional resources."
  type        = string
}

variable "resource_group_name" {
  description = "Dedicated state resource group in the management subscription."
  type        = string
  default     = "rg-alz-tfstate-weu"
}

variable "storage_account_name" {
  description = "Globally unique storage account name, 3 to 24 lowercase letters and digits."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name)) && var.storage_account_name != "replacewithstateaccount"
    error_message = "Choose an available, real storage account name."
  }
}

variable "allowed_client_ipv4" {
  description = "Public IPv4 address of the trusted lab operator's workstation; do not use a private LAN address."
  type        = string
  validation {
    condition     = can(cidrnetmask("${var.allowed_client_ipv4}/32")) && var.allowed_client_ipv4 != "203.0.113.10"
    error_message = "Replace the documentation address with your current public IPv4 address."
  }
}

# Opt in only after Security workspace deployment and ingestion cost review.
variable "security_workspace_resource_id" {
  description = "ARM ID of the existing Security workspace for state Blob diagnostics; null leaves logging disabled until approved."
  type        = string
  default     = null

  validation {
    condition = var.security_workspace_resource_id == null ? true : can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/rg-alz-security-weu/providers/Microsoft\\.OperationalInsights/workspaces/law-alz-security-weu$", var.security_workspace_resource_id)) && !startswith(
      lower(var.security_workspace_resource_id), "/subscriptions/${lower(var.subscription_id)}/"
    )
    error_message = "Provide the existing project Security workspace ARM ID in a separate subscription, or leave null."
  }
}
