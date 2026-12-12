terraform {
  required_version = ">= 1.5.0"

  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }

  # This configuration is deliberately not applied in the lab. A real project
  # would configure this backend with its own bucket and access controls.
  backend "s3" {}
}

provider "digitalocean" {}

resource "digitalocean_vpc" "app" {
  name     = "catshop-lab-04"
  region   = var.region
  ip_range = var.vpc_cidr
}

resource "digitalocean_droplet" "web" {
  count = 2

  name     = "catshop-web-${count.index}"
  region   = var.region
  size     = var.droplet_size
  image    = var.droplet_image
  vpc_uuid = digitalocean_vpc.app.id
  tags     = ["catshop", "web"]
}

resource "digitalocean_loadbalancer" "app" {
  name   = "catshop-lb"
  region = var.region

  forwarding_rule {
    entry_protocol  = "http"
    entry_port      = 80
    target_protocol = "http"
    target_port     = 80
  }

  healthcheck {
    protocol                 = "http"
    port                     = 80
    path                     = "/health"
    check_interval_seconds   = 10
    response_timeout_seconds = 5
    unhealthy_threshold      = 3
    healthy_threshold        = 2
  }

  droplet_ids = digitalocean_droplet.web[*].id
}

resource "digitalocean_database_cluster" "postgres" {
  name       = "catshop-postgres"
  engine     = "pg"
  version    = var.postgres_version
  region     = var.region
  size       = var.database_size
  node_count = 1
}
