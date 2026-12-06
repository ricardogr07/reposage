output "fqdn" {
  description = "Public hostname of the deployed server."
  value       = azurerm_container_app.server.latest_revision_fqdn
}
