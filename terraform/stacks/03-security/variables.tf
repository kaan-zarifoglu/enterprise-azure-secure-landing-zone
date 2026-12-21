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

variable "corp_subscription_id" {
  description = "Corporate workload subscription ID"
  type        = string
}