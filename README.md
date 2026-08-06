# HCP Terraform execution status → Port

This stack creates a Port generic webhook and an HCP Terraform project-level
notification configuration. HCP Terraform sends terminal run events directly
to Port, where the webhook updates the matching `nocode_hcp_deployment` entity.

## Module structure

The repository root is the parent module. It configures the Port and HCP
Terraform providers, looks up the `NoCode-Deployments` project, and composes
the child module at `modules/hcp_terraform_run_status`.

The child module owns the `port_webhook` and
`tfe_project_notification_configuration` resources. It inherits provider
configuration from the parent and does not declare provider blocks.

## Terraform CE GitHub Actions webhook

The `ce_github_actions_run_status` child module creates a dedicated SHA-256
HMAC-protected webhook for Terraform Community Edition GitHub Actions runs.
It is independent of the disabled HCP notification integration, which remains
blocked until Port supports HCP Terraform's SHA512 signatures.

Set `TF_VAR_ce_webhook_secret` to the same secret configured as
`PORT_CE_WEBHOOK_SECRET` in the Community Edition repository. After apply,
set `PORT_CE_WEBHOOK_URL` to the `ce_port_webhook_url` output.

## Status mapping

- `run:completed` updates the deployment to `Applied`.
- `run:errored` updates the deployment to `Errored`.

Only workspaces in the `simon-port` organization whose name begins with
`hcp-` are processed. The webhook also records the run ID, run URL, status,
and update timestamp.

## Prerequisites

- Terraform 1.11 or later.
- A Port client ID and secret with permission to manage webhooks.
- An HCP Terraform user or team token with permission to manage project
  notification configurations.
- An S3 bucket used for shared Terraform state. The GitHub Actions workflow
  stores this stack's state at `simon-port/port-status/terraform.tfstate` and
  uses S3 lockfiles for concurrency control.

Export credentials without committing them:

```bash
export TF_VAR_port_client_id="..."
export TF_VAR_port_client_secret="..."
export TF_VAR_tfe_token="..."
export TF_VAR_hcp_notification_token="..."
```

Then initialize, review, and apply:

```bash
terraform init
terraform plan
terraform apply
```

HCP Terraform verifies the Port endpoint when the notification is enabled.
After applying this stack, run a no-code Lambda workspace once successfully
and once with an intentionally invalid configuration. Confirm Port updates the
matching deployment with the expected terminal status and HCP run URL.
