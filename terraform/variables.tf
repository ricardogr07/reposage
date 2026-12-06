variable "resource_group_name" {
  description = "Existing resource group to deploy into."
  type        = string
}

variable "location" {
  description = "Azure region for the Container App environment."
  type        = string
  default     = "eastus"
}

variable "image_tag" {
  description = "Tag of ghcr.io/ricardogr07/reposage-server to deploy."
  type        = string
  default     = "latest"
}

variable "github_token" {
  description = "Optional GITHUB_TOKEN for auditing private repos. Empty string disables the env var."
  type        = string
  default     = ""
  sensitive   = true
}

variable "anthropic_api_key" {
  description = "Optional ANTHROPIC_API_KEY for AI-enriched audits. Empty string disables the env var."
  type        = string
  default     = ""
  sensitive   = true
}

variable "openai_api_key" {
  description = "Optional OPENAI_API_KEY for AI-enriched audits. Empty string disables the env var."
  type        = string
  default     = ""
  sensitive   = true
}

variable "alert_email_address" {
  description = "Optional email for the restart-count alert. Empty string disables alerting."
  type        = string
  default     = ""
}
