variable "workload" {
  description = "Short workload or application name used in CAF naming (vgw-<workload>-<environment>[-<location_short>][-<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Explicit resource name. Retain the vgw- prefix."
  type        = string
  default     = null
  validation {
    condition     = length(var.name_override == null ? local.generated_name : var.name_override) <= 60 && can(regex("^vgw-[a-z0-9]+(-[a-z0-9]+)*$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    error_message = "Use a vgw- name of at most 60 characters with alphanumeric segments and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that owns the resource."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region for the resource."
  type        = string
  nullable    = false
}

variable "enable_default_tags" {
  description = "When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Map of resource tags to apply to the resources. Overrides default tags on matching keys."
  type        = map(string)
  default     = {}
}

variable "monitoring" {
  description = "Optional metric rules scoped to this resource. Per-rule action groups override the shared list."
  type = object({
    activity_alerts = optional(map(object({
      enabled          = optional(bool, true)
      operation_name   = string
      status           = optional(string)
      action_group_ids = optional(list(string))
    })), {})
    diagnostics      = optional(object({ workspace_id = string }))
    enabled          = optional(bool, true)
    instance         = optional(string)
    action_group_ids = optional(list(string), [])
    alerts = optional(map(object({
      metric_name    = string
      aggregation    = optional(string, "Average")
      operator       = optional(string, "GreaterThanOrEqual")
      threshold      = optional(number)
      severity_alias = optional(string)
      dynamic_threshold = optional(object({
        alert_sensitivity        = optional(string, "Medium")
        evaluation_total_count   = optional(number, 4)
        evaluation_failure_count = optional(number, 4)
        ignore_data_before       = optional(string)
      }))
      severity           = optional(number, 2)
      enabled            = optional(bool, true)
      description        = optional(string)
      frequency          = optional(string, "PT1M")
      window_size        = optional(string, "PT5M")
      runbook_url        = optional(string)
      webhook_properties = optional(map(string), {})
      dimensions         = optional(map(object({ operator = optional(string, "Include"), values = list(string) })), {})
      action_group_ids   = optional(list(string))
    })), {})
  })
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for alert in values(var.monitoring.alerts) : (alert.threshold == null) != (alert.dynamic_threshold == null)])
    error_message = "Each alert requires either threshold or dynamic_threshold."
  }
}

variable "subnet_id" {
  description = "Dedicated GatewaySubnet resource ID."
  type        = string
  nullable    = false
  validation {
    condition     = can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]Network/virtualNetworks/[^/]+/subnets/(?-i:GatewaySubnet)$", var.subnet_id))
    error_message = "Supply a valid subnet_id resource ID."
  }
}

variable "sku" {
  description = "Zone-capable VPN Gateway SKU."
  type        = string
  default     = "VpnGw1AZ"
  nullable    = false
  validation {
    condition     = can(regex("^VpnGw[1-5]AZ$", var.sku))
    error_message = "Use VpnGw1AZ through VpnGw5AZ."
  }
}

variable "generation" {
  description = "Defaults to Generation1 for VpnGw1AZ and Generation2 otherwise."
  type        = string
  default     = null
  validation {
    condition     = var.generation == null ? true : (var.generation == "Generation1" && contains(["VpnGw1AZ", "VpnGw2AZ", "VpnGw3AZ"], var.sku)) || (var.generation == "Generation2" && var.sku != "VpnGw1AZ")
    error_message = "Choose a generation compatible with the VPN Gateway SKU."
  }
}

variable "public_ip_ids" {
  description = "Ordered public IP resource IDs. Two addresses enable active-active."
  type        = list(string)
  nullable    = false
  validation {
    condition     = contains([1, 2], length(var.public_ip_ids)) && length(distinct([for id in var.public_ip_ids : lower(id)])) == length(var.public_ip_ids) && alltrue([for id in var.public_ip_ids : can(regex("(?i)/providers/Microsoft[.]Network/publicIPAddresses/[^/]+$", id))])
    error_message = "Supply one or two distinct public IP IDs."
  }
}

variable "bgp" {
  description = "Optional BGP parameters. Omit to disable."
  type        = object({ asn = optional(number, 65515), peer_weight = optional(number, 0) })
  default     = null
  validation {
    condition     = var.bgp == null ? true : var.bgp.asn > 0 && var.bgp.asn < 4294967295 && floor(var.bgp.asn) == var.bgp.asn && var.bgp.peer_weight >= 0
    error_message = "Provide a valid BGP ASN and nonnegative peer weight."
  }
}
