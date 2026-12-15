variable "docker_host" {
  type = string
}

variable "public_url" {
  type = string
}

variable "edge_network" {
  type    = string
  default = "catshop-lab-05-edge"
}

variable "image" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "app_secret" {
  type      = string
  sensitive = true
}

variable "cat_greeting" {
  type = string
}

variable "git_sha" {
  type = string
}

variable "registry_username" {
  type = string
}

variable "registry_token" {
  type      = string
  sensitive = true
}
