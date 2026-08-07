terraform {
  required_version = ">= 1.11.0"

  backend "s3" {}

  required_providers {
    port = {
      source  = "port-labs/port-labs"
      version = "~> 2.21"
    }
    tfe = {
      source  = "hashicorp/tfe"
      version = ">= 0.65.0, < 1.0.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.7"
    }
  }
}
