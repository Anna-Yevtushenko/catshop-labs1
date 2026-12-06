output "url" {
  description = "The URL served by the proxy."
  value       = var.public_url != null ? var.public_url : "http://${var.bind_ip}:${var.port}"
}
