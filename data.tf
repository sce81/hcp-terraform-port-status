data "tfe_project" "nocode_deployments" {
  count = var.enable_hcp_run_status ? 1 : 0

  organization = var.hcp_organization
  name         = var.hcp_project_name
}
