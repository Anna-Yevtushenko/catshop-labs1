terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

locals {
  image_digest = split("@", var.image)[1]
}

resource "docker_network" "environment" {
  name = "catshop-${var.environment}"
}

resource "docker_volume" "database" {
  name = "catshop-${var.environment}-postgres"
}

data "docker_network" "edge" {
  name = "catshop-lab-05-edge"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "database" {
  name  = "catshop-${var.environment}-db"
  image = docker_image.postgres.image_id

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  networks_advanced {
    name = docker_network.environment.name
  }

  volumes {
    volume_name    = docker_volume.database.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_container" "app" {
  count = 2

  name     = "catshop-${var.environment}-app-${count.index}"
  image    = docker_image.app.image_id
  hostname = "catshop-${var.environment}-app-${count.index}"

  env = [
    "APP_ENV=${var.environment}",
    "INSTANCE_ID=${count.index}",
    "DATABASE_URL=postgresql://catshop:${var.db_password}@catshop-${var.environment}-db:5432/catshop",
    "APP_SECRET=${var.app_secret}",
    "CAT_GREETING=${var.cat_greeting}",
    "GIT_SHA=${var.git_sha}",
    "IMAGE_DIGEST=${local.image_digest}",
  ]

  networks_advanced {
    name = docker_network.environment.name
  }

  depends_on = [docker_container.database]
}

resource "docker_container" "proxy" {
  name  = "catshop-${var.environment}-proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.environment.name
  }

  networks_advanced {
    name = data.docker_network.edge.name
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.app[*].name
    })
  }

  depends_on = [docker_container.app]
}
