variable "region" {
  description = "DigitalOcean region where every resource is placed."
  type        = string
  default     = "fra1"
}

variable "vpc_cidr" {
  description = "Private address range for the application VPC."
  type        = string
  default     = "10.20.0.0/24"
}

variable "droplet_image" {
  description = "DigitalOcean image slug for the web instances."
  type        = string
  default     = "ubuntu-24-04-x64"
}

variable "droplet_size" {
  description = "DigitalOcean size slug for each web instance."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "database_size" {
  description = "DigitalOcean managed database size slug."
  type        = string
  default     = "db-s-1vcpu-1gb"
}

variable "postgres_version" {
  description = "PostgreSQL major version supported by DigitalOcean."
  type        = string
  default     = "16"
}
