variable "port_client_id" {
  description = "Port API client ID. Supply with TF_VAR_port_client_id."
  type        = string
  sensitive   = true
}

variable "port_client_secret" {
  description = "Port API client secret. Supply with TF_VAR_port_client_secret."
  type        = string
  sensitive   = true
}

variable "tfe_token" {
  description = "HCP Terraform user or team token with project notification permissions. Supply with TF_VAR_tfe_token."
  type        = string
  sensitive   = true
  default     = null
}

variable "hcp_notification_token" {
  description = "Shared secret HCP Terraform uses to HMAC-sign generic notifications. Supply with TF_VAR_hcp_notification_token."
  type        = string
  sensitive   = true
  default     = null
}

variable "hcp_notification_token_version" {
  description = "Increment when rotating hcp_notification_token."
  type        = number
  default     = 1
}

variable "hcp_organization" {
  description = "HCP Terraform organization containing the no-code project."
  type        = string
  default     = "simon-port"
}

variable "hcp_project_name" {
  description = "HCP Terraform project containing no-code Lambda workspaces."
  type        = string
  default     = "NoCode-Deployments"
}

variable "enable_hcp_run_status" {
  description = "Whether to manage the HCP SHA512 webhook integration. Disabled until Port supports SHA512 signatures."
  type        = bool
  default     = false
}

variable "ce_webhook_secret" {
  description = "Shared secret used to HMAC-sign Terraform CE GitHub Actions status events."
  type        = string
  sensitive   = true
}

variable "aws_region" {
  description = "AWS region for the CE workflow callback adapter."
  type        = string
  default     = "eu-west-1"
}
