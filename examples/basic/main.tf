provider "azurerm" {
  features {}
}

module "example" {
  source              = "../.."
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
  subnet_id           = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/GatewaySubnet"
  public_ip_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev"]
}
