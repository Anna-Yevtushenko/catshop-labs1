variable "docker_host" {
  description = "Docker daemon endpoint; supplied by the deployment workflow."
  type        = string
  default     = null
  nullable    = true
}

variable "port" {
  description = "Host port used by the proxy."
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host address on which the proxy listens."
  type        = string
  default     = "127.0.0.1"
}

variable "public_url" {
  description = "Public URL supplied by the course deployment workflow."
  type        = string
  default     = null
  nullable    = true
}
