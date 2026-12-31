locals {
  caf_prefix     = "vgw"
  generated_name = lower(join("-", compact([local.caf_prefix, var.workload, var.environment, var.location_short, var.instance])))
  name           = var.name_override == null ? local.generated_name : lower(var.name_override)
  default_tags = var.enable_default_tags ? {
    Environment = var.environment
    Workload    = var.workload
    ManagedBy   = "Terraform"
  } : {}
  tags = merge(local.default_tags, var.tags)
}
