output "hcp_port_webhook_url" {
  description = "Port endpoint receiving HCP Terraform terminal run notifications when that integration is enabled."
  value       = try(module.hcp_terraform_run_status[0].port_webhook_url, null)
}

output "ce_port_webhook_url" {
  description = "Port endpoint receiving signed Terraform CE GitHub Actions lifecycle events."
  value       = module.ce_github_actions_run_status.port_webhook_url
}

output "ce_workflow_callback_url" {
  description = "Callback adapter receiving signed CE lifecycle events for Port workflow-stage updates."
  value       = module.ce_workflow_callback_adapter.url
}

output "hcp_project_id" {
  description = "HCP Terraform project protected by the notification configuration."
  value       = try(data.tfe_project.nocode_deployments[0].id, null)
}
