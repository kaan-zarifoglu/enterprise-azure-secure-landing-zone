variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the dedicated lab."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.tenant_id)) && var.tenant_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real Microsoft Entra tenant GUID."
  }
}

variable "subscription_id" {
  description = "Azure subscription ID for the corporate workload."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.subscription_id)) && var.subscription_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real corporate workload subscription GUID."
  }
}

variable "connectivity_subscription_id" {
  description = "Azure subscription ID for the connectivity platform."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.connectivity_subscription_id)) && var.connectivity_subscription_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real connectivity subscription GUID."
  }
}

variable "location" {
  description = "Approved Azure region for regional resources."
  type        = string
}

variable "security_workspace_resource_id" {
  description = "ARM resource ID of the existing central security Log Analytics workspace; use the 03-security output, not the workspace/customer GUID."
  type        = string

  validation {
    condition = can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\\.OperationalInsights/workspaces/[^/]+$", var.security_workspace_resource_id)) && !startswith(
      lower(var.security_workspace_resource_id), "/subscriptions/${lower(var.subscription_id)}/"
    )
    error_message = "Provide a Log Analytics workspace ARM resource ID in the separate security subscription."
  }
}

variable "spoke_address_space" {
  description = "IPv4 CIDR address spaces allocated to the spoke virtual network."
  type        = list(string)

  validation {
    condition     = length(var.spoke_address_space) > 0 && alltrue([for prefix in var.spoke_address_space : can(cidrnetmask(prefix))])
    error_message = "Provide at least one valid IPv4 CIDR address space for the spoke."
  }
}

variable "workload_address_prefixes" {
  description = "IPv4 CIDR prefixes allocated to the workload subnet; must be contained in the spoke address space."
  type        = list(string)

  validation {
    condition     = length(var.workload_address_prefixes) > 0 && alltrue([for prefix in var.workload_address_prefixes : can(cidrnetmask(prefix))])
    error_message = "Provide at least one valid IPv4 CIDR prefix for the workload subnet."
  }
}

variable "private_endpoint_address_prefixes" {
  description = "IPv4 CIDR prefixes allocated to the private-endpoint subnet; must be contained in the spoke address space."
  type        = list(string)

  validation {
    condition     = length(var.private_endpoint_address_prefixes) > 0 && alltrue([for prefix in var.private_endpoint_address_prefixes : can(cidrnetmask(prefix))])
    error_message = "Provide at least one valid IPv4 CIDR prefix for the private-endpoint subnet."
  }
}

variable "tags" {
  description = "Project and ownership tags applied to resources that support tagging."
  type        = map(string)
  default = {
    project     = "enterprise-azure-secure-landing-zone"
    environment = "lab"
    owner       = "workload-team"
    purpose     = "corp-workload"
    managed-by  = "terraform"
  }
}

variable "enable_validation_vm" {
  description = "Opt in to the temporary private VM used for network and identity validation; disable after evidence capture."
  type        = bool
  default     = false
}

variable "github_oidc_subject" {
  description = "Exact immutable subject observed in the approved GitHub oidc-readonly environment. Null disables federation."
  type        = string
  default     = null

  validation {
    condition     = var.github_oidc_subject == null ? true : can(regex("^repo:[A-Za-z0-9_.-]+@[0-9]+/[A-Za-z0-9_.-]+@[0-9]+:environment:oidc-readonly$", var.github_oidc_subject))
    error_message = "Provide the exact immutable OIDC subject from the subject-only preflight, or leave null."
  }
}

variable "validation_vm_size" {
  description = "Azure VM size for the temporary validation client; confirm availability and price before deployment."
  type        = string
  default     = "Standard_B1s"
}

variable "validation_vm_zone" {
  description = "Optional availability zone for the temporary validation VM; choose a zone available to the subscription."
  type        = string
  default     = null

  validation {
    condition     = var.validation_vm_zone == null ? true : contains(["1", "2", "3"], var.validation_vm_zone)
    error_message = "Provide availability zone 1, 2, 3 or null for regional placement."
  }
}

variable "validation_vm_ssh_public_key" {
  description = "OpenSSH public key for the validation VM administrator. Never supply a private key."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_validation_vm || can(regex("^(ssh-rsa|ssh-ed25519) [A-Za-z0-9+/=]+( .*)?$", trimspace(var.validation_vm_ssh_public_key)))
    error_message = "When enabling the validation VM, provide an OpenSSH RSA or Ed25519 public key."
  }
}
