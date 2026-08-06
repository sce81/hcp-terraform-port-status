output "port_webhook_url" {
  description = "Port endpoint receiving HCP Terraform terminal run notifications."
  value       = module.hcp_terraform_run_status.port_webhook_url
}

output "hcp_project_id" {
  description = "HCP Terraform project protected by the notification configuration."
  value       = data.tfe_project.nocode_deployments.id
}
