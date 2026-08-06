variable "enabled" {
  description = "Whether to create the HCP Terraform notification resources."
  type        = bool
}

variable "hcp_notification_token" {
  description = "Shared secret HCP Terraform uses to HMAC-sign generic notifications."
  type        = string
  sensitive   = true
}

variable "hcp_notification_token_version" {
  description = "Increment when rotating hcp_notification_token."
  type        = number
}

variable "hcp_organization" {
  description = "HCP Terraform organization allowed to send notifications."
  type        = string
}

variable "hcp_project_id" {
  description = "HCP Terraform project ID receiving the notification configuration."
  type        = string
}
