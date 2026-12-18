output "id" {
  value       = azurerm_linux_function_app.this.id
  description = "ID of the Function App"
}

output "name" {
  value       = azurerm_linux_function_app.this.name
  description = "Name of the Function App"
}

output "default_hostname" {
  value       = azurerm_linux_function_app.this.default_hostname
  description = "Default hostname of the Function App"
}

output "principal_id" {
  value       = azurerm_linux_function_app.this.identity[0].principal_id
  description = "Principal ID of the Function App identity"
}

output "staging_principal_id" {
  value       = var.app_staging_slot_enabled ? azurerm_linux_function_app_slot.staging[0].identity[0].principal_id : null
  description = "Principal ID of the system-assigned identity of the staging slot"
}
