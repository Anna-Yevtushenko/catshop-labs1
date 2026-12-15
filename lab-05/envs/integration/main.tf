terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host

  registry_auth {
    address  = "ghcr.io"
    username = var.registry_username
    password = var.registry_token
  }
}

module "stack" {
  source       = "../../modules/stack"
  environment  = "integration"
  edge_network = var.edge_network
  image        = var.image
  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting
  git_sha      = var.git_sha
}

output "url" {
  value = "${trimsuffix(var.public_url, "/")}/integration/"
}
