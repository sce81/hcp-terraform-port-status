provider "port" {
  client_id = var.port_client_id
  secret    = var.port_client_secret
  base_url  = "https://api.port.io"
}

provider "tfe" {
  token = var.tfe_token
}

provider "aws" {
  region = var.aws_region
}
