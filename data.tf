data "tfe_project" "nocode_deployments" {
  organization = var.hcp_organization
  name         = var.hcp_project_name
}
