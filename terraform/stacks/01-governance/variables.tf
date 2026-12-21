variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the dedicated lab."
  type        = string
}

variable "subscription_id" {
  description = "Target Azure subscription ID; confirm scope before planning."
  type        = string
}

variable "location" {
  description = "Approved workload region enforced by the Allowed Locations policy."
  type        = string

  validation {
    condition     = var.location == "westeurope"
    error_message = "The reviewed lab policy permits westeurope only. Review the governance design before changing this region."
  }
}

variable "security_workspace_resource_id" {
  description = "ARM resource ID of the deployed central security Log Analytics workspace (from the 03-security output). Leave null until the Security stack exists to defer its audit assignment."
  type        = string
  default     = null

  validation {
    condition = var.security_workspace_resource_id == null ? true : can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\\.OperationalInsights/workspaces/[^/]+$", var.security_workspace_resource_id)) && startswith(
      lower(var.security_workspace_resource_id), "/subscriptions/${lower(var.subscription_associations.security)}/"
    )
    error_message = "Provide a Log Analytics workspace ARM resource ID within the declared security subscription."
  }
}

variable "storage_public_network_effect" {
  description = "Public network access guardrail effect. Promote from Audit to Deny only after scope and compliance review."
  type        = string
  default     = "Deny"

  validation {
    condition     = contains(["Audit", "Deny"], var.storage_public_network_effect)
    error_message = "Select Audit or Deny."
  }
}

variable "storage_shared_key_effect" {
  description = "Storage shared-key guardrail effect. Promote from Audit to Deny only after checking Entra authentication compatibility."
  type        = string
  default     = "Deny"

  validation {
    condition     = contains(["Audit", "Deny"], var.storage_shared_key_effect)
    error_message = "Select Audit or Deny."
  }
}

variable "corp_rg_project_tag_effect" {
  description = "Corp resource-group project tag guardrail. Audit existing untagged groups before enforcing Deny."
  type        = string
  default     = "Deny"

  validation {
    condition     = contains(["Audit", "Deny"], var.corp_rg_project_tag_effect)
    error_message = "Select Audit or Deny."
  }
}

variable "subscription_associations" {
  description = "Existing subscription GUIDs keyed by the observed child management group IDs."
  type = object({
    connectivity = string
    management   = string
    security     = string
    corp         = string
    sandbox      = string
  })

  validation {
    condition = alltrue([
      for id in values(var.subscription_associations) :
      can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", id)) && id != "00000000-0000-0000-0000-000000000000"
    ]) && length(distinct([for id in values(var.subscription_associations) : lower(id)])) == 5
    error_message = "Provide five distinct, real subscription GUIDs from the dedicated lab tenant."
  }
}
