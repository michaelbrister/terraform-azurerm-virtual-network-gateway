module "activity_alert" {
  source              = "git::https://github.com/michaelbrister/terraform-azurerm-monitor-activity-log-alert.git?ref=v0.1.0"
  for_each            = var.monitoring.enabled ? var.monitoring.activity_alerts : {}
  workload            = var.workload
  environment         = var.environment
  location_short      = var.location_short
  instance            = var.instance
  rule_name           = each.key
  enabled             = each.value.enabled
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_virtual_network_gateway.this.id]
  category            = "Administrative"
  operation_name      = each.value.operation_name
  status              = each.value.status
  action_group_ids    = each.value.action_group_ids == null ? var.monitoring.action_group_ids : each.value.action_group_ids
  tags                = var.tags
  enable_default_tags = var.enable_default_tags
}
