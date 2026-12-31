mock_provider "azurerm" {}
variables {
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
  subnet_id           = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/GatewaySubnet"
  public_ip_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev"]
}
run "defaults" {
  command = plan
  assert {
    condition     = !output.active_active && !output.bgp_enabled && azurerm_virtual_network_gateway.this.generation == "Generation1"
    error_message = "Unexpected defaults configuration."
  }
}
run "complete" {
  command = plan
  variables {
    sku        = "VpnGw2AZ"
    bgp        = {}
    monitoring = { alerts = { packet-drops = { metric_name = "TunnelIngressPacketDropCount", aggregation = "Total", operator = "GreaterThan", threshold = 10 } }, diagnostics = { workspace_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders" } }
  }
  assert {
    condition     = output.bgp_enabled && azurerm_virtual_network_gateway.this.generation == "Generation2" && length(module.diagnostics) == 1
    error_message = "Unexpected complete configuration."
  }
}
run "active_active" {
  command = plan
  variables {
    public_ip_ids = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev", "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev-secondary"]
  }
  assert {
    condition     = output.active_active && length(azurerm_virtual_network_gateway.this.ip_configuration) == 2
    error_message = "Check active_active."
  }
}
