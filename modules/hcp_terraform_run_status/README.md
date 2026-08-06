# HCP Terraform run status child module

Creates the Port generic webhook and HCP Terraform project notification that
report terminal no-code Lambda run status to `nocode_hcp_deployment`.

This child module expects provider configuration from its parent module. It
does not declare provider blocks.
