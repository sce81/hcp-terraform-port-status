# HCP Terraform execution status → Port

This stack creates a Port generic webhook and an HCP Terraform project-level
notification configuration. HCP Terraform sends terminal run events directly
to Port, where the webhook updates the matching `nocode_hcp_deployment` entity.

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
