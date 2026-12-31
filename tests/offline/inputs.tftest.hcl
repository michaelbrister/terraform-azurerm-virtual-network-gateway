variables {
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
  subnet_id           = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/GatewaySubnet"
  public_ip_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev"]
}
run "naming" {
  command = plan
  assert {
    condition     = local.name == "${local.caf_prefix}-orders-dev"
    error_message = "Check generated name."
  }
}
run "invalid_public_ip_ids" {
  command = plan
  variables { public_ip_ids = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev", "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev"] }
  expect_failures = [var.public_ip_ids]
}
run "invalid_generation" {
  command = plan
  variables { generation = "Generation2" }
  expect_failures = [var.generation]
}
run "invalid_subnet_id" {
  command = plan
  variables { subnet_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/workloads" }
  expect_failures = [var.subnet_id]
}
