variable "lb_probes" {
  description = <<EOT
Map of lb_probes, attributes below
Required:
    - loadbalancer_id
    - name
    - port
Optional:
    - interval_in_seconds
    - no_healthy_backends_behavior
    - number_of_probes
    - probe_threshold
    - protocol
    - request_path
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    loadbalancer_id              = string
    name                         = string
    port                         = number
    interval_in_seconds          = optional(number)
    no_healthy_backends_behavior = optional(string)
    number_of_probes             = optional(number)
    probe_threshold              = optional(number)
    protocol                     = optional(string)
    request_path                 = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.lb_probes : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_probes : (
        can(regex("^(/[^/]+/[^/]+)+$", v.loadbalancer_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_probes : (
        v.protocol == null || (contains(["Http", "Https", "Tcp"], v.protocol))
      )
    ])
    error_message = "must be one of: \"Http\", \"Https\", \"Tcp\""
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_probes : (
        v.probe_threshold == null || (v.probe_threshold >= 1 && v.probe_threshold <= 100)
      )
    ])
    error_message = "must be between 1 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_probes : (
        v.interval_in_seconds == null || (v.interval_in_seconds >= 5)
      )
    ])
    error_message = "must be at least 5"
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_probes : (
        v.no_healthy_backends_behavior == null || (contains(["AllProbedDown", "AllProbedUp"], v.no_healthy_backends_behavior))
      )
    ])
    error_message = "must be one of: \"AllProbedDown\", \"AllProbedUp\""
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

