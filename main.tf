provider "port" {
  client_id = var.port_client_id
  secret    = var.port_client_secret
  base_url  = "https://api.port.io"
}

provider "tfe" {
  token = var.tfe_token
}

data "tfe_project" "nocode_deployments" {
  organization = var.hcp_organization
  name         = var.hcp_project_name
}

resource "port_webhook" "hcp_terraform_run_status" {
  identifier  = "hcp_terraform_run_status"
  title       = "HCP Terraform run status"
  description = "Receives terminal HCP Terraform run notifications for no-code Lambda workspaces."
  icon        = "Terraform"
  enabled     = true

  security = {
    secret                = var.hcp_notification_token
    signature_header_name = "x-tfe-notification-signature"
    signature_algorithm   = "sha512"
  }

  mappings = [
    {
      blueprint = "nocode_hcp_deployment"
      operation = { type = "create" }
      filter    = <<-JQ
        (.body.organization_name == "${var.hcp_organization}") and
        (.body.workspace_name | startswith("hcp-")) and
        (.body.notifications | any(.[]; .trigger == "run:completed" or .trigger == "run:errored"))
      JQ
      entity = {
        identifier = ".body.workspace_name"
        title      = ".body.workspace_name"
        properties = {
          status             = <<-JQ
            if (.body.notifications | any(.[]; .trigger == "run:completed")) then
              "Applied"
            else
              "Errored"
            end
          JQ
          hcp_run_url        = ".body.run_url"
          hcp_run_id         = ".body.run_id"
          hcp_run_status     = "(.body.notifications | map(select(.trigger == \"run:completed\" or .trigger == \"run:errored\")) | last | .run_status)"
          hcp_run_updated_at = "(.body.notifications | map(select(.trigger == \"run:completed\" or .trigger == \"run:errored\")) | last | .run_updated_at)"
        }
        relations = {
          service = "'hcp-terraform-lambdas'"
        }
      }
    }
  ]
}

resource "tfe_project_notification_configuration" "port_run_status" {
  name             = "Port no-code Lambda execution status"
  enabled          = true
  destination_type = "generic"
  project_id       = data.tfe_project.nocode_deployments.id
  url              = port_webhook.hcp_terraform_run_status.url
  token_wo         = var.hcp_notification_token
  token_wo_version = var.hcp_notification_token_version
  triggers         = ["run:completed", "run:errored"]
}
