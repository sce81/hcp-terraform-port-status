resource "port_webhook" "ce_github_actions_run_status" {
  identifier  = "ce_github_actions_run_status"
  title       = "Terraform CE run status"
  description = "Receives HMAC-signed Terraform Community Edition GitHub Actions lifecycle events."
  icon        = "Terraform"
  enabled     = true

  security = {
    secret                = var.ce_webhook_secret
    signature_header_name = "x-port-signature"
    signature_algorithm   = "sha256"
  }

  mappings = [
    {
      blueprint = "community_lambda_deployment"
      operation = { type = "create" }
      filter    = ".body.event as $event | [\"plan_started\", \"plan_completed\", \"apply_started\", \"apply_completed\", \"execution_failed\"] | index($event) != null"
      entity = {
        identifier = ".body.deployment.identifier"
        title      = ".body.deployment.identifier"
        properties = {
          status             = ".body.deployment.status"
          stage              = ".body.deployment.stage"
          environment        = ".body.deployment.environment"
          project            = ".body.deployment.project"
          pipeline           = ".body.deployment.pipeline"
          function_name      = ".body.deployment.function_name"
          github_actions_url = ".body.deployment.github_actions_url"
          requested_at       = ".body.deployment.requested_at"
          deployment_source  = "'terraform-ce-gha'"
        }
        relations = {
          service = "'terraform-ce-lambdas'"
        }
      }
    },
    {
      blueprint = "aws_lambda_function"
      operation = { type = "create" }
      filter    = ".body.event == \"apply_completed\""
      entity = {
        identifier = ".body.lambda.identifier"
        title      = ".body.lambda.identifier"
        properties = {
          status        = "'Active'"
          function_name = ".body.lambda.function_name"
          environment   = ".body.lambda.environment"
          project       = ".body.lambda.project"
          provider      = "'AWS'"
        }
        relations = {
          deployment = ".body.lambda.deployment"
          service    = "'terraform-ce-lambdas'"
        }
      }
    },
    {
      blueprint = "aws_lambda_function"
      operation = { type = "create" }
      filter    = ".body.event == \"destroy\""
      entity = {
        identifier = ".body.lambda.identifier"
        title      = ".body.lambda.identifier"
        properties = {
          status        = "'Destroyed'"
          function_name = ".body.lambda.function_name"
          environment   = ".body.lambda.environment"
          project       = ".body.lambda.project"
          provider      = "'AWS'"
        }
        relations = {
          deployment = ".body.lambda.deployment"
          service    = "'terraform-ce-lambdas'"
        }
      }
    }
  ]
}
