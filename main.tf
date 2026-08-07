module "hcp_terraform_run_status" {
  count  = var.enable_hcp_run_status ? 1 : 0
  source = "./modules/hcp_terraform_run_status"

  enabled                        = var.enable_hcp_run_status
  hcp_notification_token         = var.hcp_notification_token
  hcp_notification_token_version = var.hcp_notification_token_version
  hcp_organization               = var.hcp_organization
  hcp_project_id                 = data.tfe_project.nocode_deployments[0].id
}

module "ce_github_actions_run_status" {
  source = "./modules/ce_github_actions_run_status"

  ce_webhook_secret = var.ce_webhook_secret
}

module "ce_workflow_callback_adapter" {
  source = "./modules/ce_workflow_callback_adapter"

  ce_webhook_secret  = var.ce_webhook_secret
  port_client_id     = var.port_client_id
  port_client_secret = var.port_client_secret
}

moved {
  from = port_webhook.hcp_terraform_run_status
  to   = module.hcp_terraform_run_status[0].port_webhook.hcp_terraform_run_status
}

moved {
  from = tfe_project_notification_configuration.port_run_status
  to   = module.hcp_terraform_run_status[0].tfe_project_notification_configuration.port_run_status
}
