variable "environment" {
  type = string
}

variable "edge_network" {
  type = string
}

variable "image" {
  type = string

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "The application image must be passed by digest."
  }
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
