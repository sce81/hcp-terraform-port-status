module "hcp_terraform_run_status" {
  source = "./modules/hcp_terraform_run_status"

  hcp_notification_token         = var.hcp_notification_token
  hcp_notification_token_version = var.hcp_notification_token_version
  hcp_organization               = var.hcp_organization
  hcp_project_id                 = data.tfe_project.nocode_deployments.id
}

moved {
  from = port_webhook.hcp_terraform_run_status
  to   = module.hcp_terraform_run_status.port_webhook.hcp_terraform_run_status
}

moved {
  from = tfe_project_notification_configuration.port_run_status
  to   = module.hcp_terraform_run_status.tfe_project_notification_configuration.port_run_status
}
