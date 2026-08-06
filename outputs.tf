output "port_webhook_url" {
  description = "Port endpoint receiving HCP Terraform terminal run notifications."
  value       = port_webhook.hcp_terraform_run_status.url
}

output "hcp_project_id" {
  description = "HCP Terraform project protected by the notification configuration."
  value       = data.tfe_project.nocode_deployments.id
}
