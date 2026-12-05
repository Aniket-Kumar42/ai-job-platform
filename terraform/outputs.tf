output "app_url" {
  description = "Open this in your browser (served through the Nginx load balancer)"
  value       = "http://localhost:${local.ports.lb}"
}

output "nagios_url" {
  description = "Nagios web interface"
  value       = "http://localhost:${local.ports.nagios}"
}

output "nagios_login" {
  description = "Nagios username and password"
  value       = "nagiosadmin / ${var.nagios_admin_password}"
  sensitive   = false
}

output "workspace" {
  description = "Active Terraform workspace"
  value       = terraform.workspace
}
