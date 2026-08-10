# Terraform CE execution status → Port

Provision the Port webhook and AWS callback adapter that make Terraform
Community Edition (CE) GitHub Actions execution visible in Port.

## What this repository provides

| Component | Responsibility |
| --- | --- |
| `ce_github_actions_run_status` | Provisions an HMAC SHA-256 Port webhook for CE plan, apply, destroy, and failure events. |
| `ce_workflow_callback_adapter` | Provisions the `ce-port-workflow-callback` Lambda, which verifies CE callbacks and advances Port workflow nodes. |

## Architecture

```text
GitHub Actions ─────→ Port CE webhook ───────────────→ community_lambda_deployment
       │
       └────────────→ AWS callback Lambda ───────────→ Port workflow node run
```

The root module composes the child modules in [main.tf](main.tf). Provider
configuration stays in the root; child modules do not declare providers.

## Quick start

1. Set the required Terraform variables as environment variables or in a
   secure variables file that is not committed.
2. Initialize, review, and apply the stack.
3. Configure the CE GitHub Actions repository with the resulting webhook URLs
   and the shared HMAC secret.
4. Run a CE plan or apply and confirm the Port entity and workflow stage
   update.

```bash
terraform init
terraform plan
terraform apply
```

## Configuration

### Required variables

| Variable | Purpose |
| --- | --- |
| `TF_VAR_port_client_id` | Port API client ID. |
| `TF_VAR_port_client_secret` | Port API client secret. |
| `TF_VAR_ce_webhook_secret` | Shared secret that signs CE GitHub Actions events and callback requests. |

Never commit any of these values.

### Community Edition GitHub Actions integration

After applying, configure the CE Lambda repository with:

- `PORT_CE_WEBHOOK_SECRET`: the same value as `TF_VAR_ce_webhook_secret`.
- `PORT_CE_WEBHOOK_URL`: the `ce_port_webhook_url` output.
- `PORT_CE_CALLBACK_URL`: the `ce_workflow_callback_url` output for signed
  Port workflow-node lifecycle updates.

The CE webhook maps plan, apply, destroy, and execution-failure events to the
`community_lambda_deployment` blueprint. A completed apply also creates or
updates the related `aws_lambda_function` entity.

## Outputs

| Output | Use |
| --- | --- |
| `ce_port_webhook_url` | Port endpoint for signed CE lifecycle events. |
| `ce_workflow_callback_url` | AWS Lambda Function URL for Port workflow-node status updates. |

## Security and operations

- The CE webhook and callback adapter validate HMAC SHA-256 signatures.
- The callback adapter stores Port credentials and the webhook secret in AWS
  Secrets Manager; its Lambda role reads only that secret and writes logs.
- The callback Lambda Function URL is public by design, so signature
  validation is the authentication boundary.
- Rotate `ce_webhook_secret` consistently in Terraform and GitHub Actions.

For the corresponding Lambda deployment workflow, see the
[Terraform Community Edition Lambda repository](../terraform-aws-lambda-community-root-module/README.md).

## Port workflow creation prompt

Use the following prompt with Port AI to create the Community Edition deployment
and destruction workflows. Replace the angle-bracket placeholders before use.

```text
Create two Port Workflows for Terraform Community Edition Lambda deployments.

Use these existing Port blueprints:
- community_lambda_deployment
- aws_lambda_function

Use GitHub integration `github-ocean` to dispatch:
- organization: <github-organization>
- repository: <github-repository>
- workflow: <github-workflow-file>
- reportWorkflowStatus: true

The GitHub workflow accepts environment, project, name, pipeline, identifier,
operation, and port_workflow_node_run_id.

Create a deploy workflow with a self-service trigger for environment, project,
and name. Derive the deployment identifier as
`ce-<environment-lowercase>-<project>-<name>` and the Lambda name as
`ce-<environment>-<project>-<name>`.

Create this visible, sequential node chain:
trigger → plan_started → run_plan → plan_completed → apply_started → run_apply
→ apply_completed

Use UPSERT_ENTITY nodes for each status node. Set these stages in order:
- Plan started
- Plan completed
- Apply started
- Apply completed

Use status Planning for plan stages, Applying for apply-started, and Succeeded
for apply-completed. The Plan dispatch uses operation `plan` and pipeline
`Plan Lambda`; the Apply dispatch uses operation `apply-only` and pipeline
`Apply Lambda`. Pass the current workflow node-run ID to both dispatches. Do
not add an approval gate to deployment or apply.

Create a destroy workflow with a self-service trigger that selects a successful
`community_lambda_deployment` whose deployment_source is `terraform-ce-gha`.
Require the confirmation text `DESTROY`.

Add a lookup_deployment WEBHOOK node:
- GET `https://api.port.io/v1/blueprints/community_lambda_deployment/entities/{{ .outputs["trigger"].deployment }}`
- Preserve `response: {{ .result.response }}`
- Preserve `deployment_id: {{ .outputs["trigger"].deployment }}`

Read deployment properties from:
`.outputs["lookup_deployment"].response.data.entity.properties`

Create this visible, sequential node chain:
trigger → lookup_deployment → destroy_plan_started → run_destroy_plan
→ destroy_plan_completed → approve_destroy → destroy_apply_started
→ run_destroy_apply → destroy_apply_completed

Set the destroy stages in order:
- Destroy plan started
- Destroy plan completed
- Destroy apply started
- Destroy apply completed

Dispatch `destroy-plan` with pipeline `Destroy plan`, then require an INPUT
approval node before dispatching `destroy-apply` with pipeline `Destroy apply`.
Configure the approval node with an approver such as <approval-email>, an
approve button labeled “Yes, destroy” with DANGER styling, and a decline button
labeled “No, reject”.

Every UPSERT_ENTITY status node must preserve all required deployment
properties: status, environment, project, function_name, github_actions_url,
and requested_at.
```

## Validation

```bash
terraform fmt -check -diff
terraform init -backend=false -input=false
terraform validate
```

After an apply, dispatch a CE plan or apply workflow and verify that the
matching Port deployment receives the expected stage.

## Support and maintenance

- Review [variables.tf](variables.tf) and [outputs.tf](outputs.tf) before
  changing integration configuration.
- Review the module sources under [modules](modules) when changing webhook
  mappings or callback behavior.
- Treat the Terraform plan as the source of truth before applying changes to
  webhooks, secrets, or the callback Lambda.
- Reuse the [README template](docs/README-template.md) when documenting a
  related repository or component.
