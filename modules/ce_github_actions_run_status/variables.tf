variable "ce_webhook_secret" {
  description = "Shared secret GitHub Actions uses to sign CE lifecycle events."
  type        = string
  sensitive   = true
}
