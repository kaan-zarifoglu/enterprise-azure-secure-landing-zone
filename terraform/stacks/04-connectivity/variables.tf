variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the dedicated lab."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.tenant_id)) && var.tenant_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real Microsoft Entra tenant GUID."
  }
}

variable "subscription_id" {
  description = "Azure subscription ID for the connectivity platform."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.subscription_id)) && var.subscription_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real connectivity subscription GUID."
  }
}

variable "location" {
  description = "Approved Azure region for regional resources."
  type        = string
}

variable "hub_address_space" {
  description = "IPv4 CIDR address spaces allocated to the hub virtual network."
  type        = list(string)

  validation {
    condition     = length(var.hub_address_space) > 0 && alltrue([for prefix in var.hub_address_space : can(cidrnetmask(prefix))])
    error_message = "Provide at least one valid IPv4 CIDR address space for the hub."
  }
}

variable "shared_services_address_prefixes" {
  description = "IPv4 CIDR prefixes allocated to the hub shared-services subnet; must be contained in the hub address space."
  type        = list(string)

  validation {
    condition     = length(var.shared_services_address_prefixes) > 0 && alltrue([for prefix in var.shared_services_address_prefixes : can(cidrnetmask(prefix))])
    error_message = "Provide at least one valid IPv4 CIDR prefix for the shared-services subnet."
  }
}

variable "tags" {
  description = "Project and ownership tags applied to resources that support tagging."
  type        = map(string)
  default = {
    project     = "enterprise-azure-secure-landing-zone"
    environment = "lab"
    owner       = "platform-team"
    purpose     = "connectivity"
    managed-by  = "terraform"
  }
}
