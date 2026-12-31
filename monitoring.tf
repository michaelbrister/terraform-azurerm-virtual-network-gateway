module "monitor_metric_alert" {
  source   = "git::https://github.com/michaelbrister/terraform-azurerm-monitor-metric-alert.git?ref=v0.1.0"
  for_each = var.monitoring.enabled ? var.monitoring.alerts : {}

  workload            = var.workload
  environment         = var.environment
  location_short      = var.location_short
  instance            = var.monitoring.instance == null ? var.instance : var.monitoring.instance
  resource_group_name = var.resource_group_name
  rule_name           = each.key
  scopes              = [azurerm_virtual_network_gateway.this.id]
  action_group_ids    = each.value.action_group_ids == null ? var.monitoring.action_group_ids : each.value.action_group_ids
  enabled             = each.value.enabled
  description         = each.value.description
  severity            = each.value.severity
  frequency           = each.value.frequency
  window_size         = each.value.window_size
  runbook_url         = each.value.runbook_url
  webhook_properties  = each.value.webhook_properties
  enable_default_tags = var.enable_default_tags
  tags                = var.tags
  severity_alias      = each.value.severity_alias
  dynamic_criteria = each.value.dynamic_threshold == null ? null : merge(each.value.dynamic_threshold, {
    metric_namespace = "Microsoft.Network/virtualNetworkGateways"
    metric_name      = each.value.metric_name
    aggregation      = each.value.aggregation
    operator         = each.value.operator
    dimensions       = each.value.dimensions
  })
  criteria = each.value.dynamic_threshold != null ? [] : [{
    metric_namespace = "Microsoft.Network/virtualNetworkGateways"
    metric_name      = each.value.metric_name
    aggregation      = each.value.aggregation
    operator         = each.value.operator
    threshold        = each.value.threshold
    dimensions       = each.value.dimensions
  }]
}
