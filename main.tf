resource "azurerm_virtual_network_gateway" "this" {
  name                = local.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = local.tags
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = var.sku
  generation          = coalesce(var.generation, var.sku == "VpnGw1AZ" ? "Generation1" : "Generation2")
  active_active       = length(var.public_ip_ids) == 2
  bgp_enabled         = var.bgp != null

  dynamic "ip_configuration" {
    for_each = var.public_ip_ids
    content {
      name                          = "gateway-${ip_configuration.key + 1}"
      public_ip_address_id          = ip_configuration.value
      private_ip_address_allocation = "Dynamic"
      subnet_id                     = var.subnet_id
    }
  }

  dynamic "bgp_settings" {
    for_each = var.bgp[*]
    content {
      asn         = bgp_settings.value.asn
      peer_weight = bgp_settings.value.peer_weight
    }
  }
}
