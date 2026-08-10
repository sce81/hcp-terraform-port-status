# [Project name]

One sentence explaining what the project does, who it is for, and the main
value it provides.

## What this repository provides

- [Primary capability or deliverable]
- [Integration, automation, or library responsibility]
- [Important operational behavior]

## Architecture

Use a small diagram only when it makes the system easier to understand.

```text
User or system → Project → External service
```

Link to source files with relative links, for example:
[workflow](../.github/workflows/example.yml) or
[configuration](../main.tf).

## Quick start

1. List the minimum setup required to use the project.
2. Include the first safe command to run.
3. State what successful completion looks like.

```bash
# Replace with a safe, copyable command.
project-command
```

## Configuration

Document required configuration in a compact table. Use the exact names used by
the code and clearly distinguish secrets from non-sensitive settings.

| Name | Required | Purpose |
| --- | --- | --- |
| `EXAMPLE_SETTING` | Yes | Explain the setting. |
| `EXAMPLE_SECRET` | Yes | Describe the secret without including its value. |

State where users should store secrets and how they should be rotated. Never
include credentials, tokens, account identifiers, or private endpoints.

## Operations

Describe the supported actions, their effect, and any approval or destructive
boundaries.

| Action | Effect | Guardrail |
| --- | --- | --- |
| `example-safe-action` | Explain the result. | Safe to run. |
| `example-destructive-action` | Explain the result. | Review and approval required. |

## Validation

Include fast, repeatable checks that contributors can run locally or in CI.

```bash
# Replace with the project's validation commands.
project-format-check
project-validate
```

## Support and maintenance

- Identify the owning team, repository, or support channel.
- Link to deeper documentation with relative links.
- State the authoritative source for operational behavior.

---

## Template usage

Copy this file to a repository-root `README.md`, replace bracketed placeholders,
and delete sections that do not apply. Keep the root README focused on project
purpose, getting started, configuration, operations, validation, support, and
maintenance. Move long reference material to dedicated documentation and link
to it relatively.
