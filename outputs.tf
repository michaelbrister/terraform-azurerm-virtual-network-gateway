output "id" {
  description = "Id."
  value       = azurerm_virtual_network_gateway.this.id
}

output "name" {
  description = "Name."
  value       = azurerm_virtual_network_gateway.this.name
}

output "bgp_enabled" {
  description = "Bgp enabled."
  value       = azurerm_virtual_network_gateway.this.bgp_enabled
}

output "active_active" {
  description = "Active active."
  value       = azurerm_virtual_network_gateway.this.active_active
}

output "monitor_metric_alert_ids" {
  description = "Monitor metric alert ids."
  value       = { for k, v in module.monitor_metric_alert : k => v.id }
}

output "diagnostic_setting_id" {
  description = "Diagnostic setting id."
  value       = one(module.diagnostics[*].id)
}

output "activity_alert_ids" {
  description = "Activity alert ids."
  value       = { for k, v in module.activity_alert : k => v.id }
}
