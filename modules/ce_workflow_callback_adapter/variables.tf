variable "ce_webhook_secret" {
  description = "Shared HMAC secret used to authenticate GitHub Actions lifecycle callbacks."
  type        = string
  sensitive   = true
}

variable "port_client_id" {
  description = "Port API client ID used only by the callback adapter."
  type        = string
  sensitive   = true
}

variable "port_client_secret" {
  description = "Port API client secret used only by the callback adapter."
  type        = string
  sensitive   = true
}
