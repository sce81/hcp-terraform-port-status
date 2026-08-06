output "port_webhook_url" {
  description = "Port endpoint receiving HCP Terraform terminal run notifications."
  value       = try(port_webhook.hcp_terraform_run_status[0].url, null)
}
