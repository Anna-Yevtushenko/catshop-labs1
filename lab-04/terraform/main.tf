terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "catshop" {
  name = "catshop-lab-04"
}

resource "docker_volume" "web_content" {
  name = "catshop-lab-04-content"
}

resource "docker_volume" "postgres_data" {
  name = "catshop-lab-04-postgres"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "random_password" "postgres" {
  length  = 32
  special = true
}

resource "docker_container" "database" {
  name  = "catshop-db"
  image = docker_image.postgres.image_id

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${random_password.postgres.result}",
  ]

  networks_advanced {
    name = docker_network.catshop.name
  }

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_container" "web" {
  count = 2

  name     = "catshop-web-${count.index}"
  image    = docker_image.nginx.image_id
  hostname = "catshop-web-${count.index}"

  networks_advanced {
    name = docker_network.catshop.name
  }

  volumes {
    volume_name    = docker_volume.web_content.name
    container_path = "/usr/share/nginx/html"
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = <<-NGINX
      server {
        listen 80;

        location = /whoami {
          default_type text/plain;
          return 200 "$hostname\\n";
        }

        location = /health {
          default_type text/plain;
          return 200 "ok\\n";
        }
      }
    NGINX
  }
}

resource "docker_container" "proxy" {
  name  = "catshop-proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.catshop.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.web[*].name
    })
  }
}
