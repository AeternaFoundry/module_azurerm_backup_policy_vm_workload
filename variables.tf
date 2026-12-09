variable "backup_policy_vm_workloads" {
  description = <<EOT
Map of backup_policy_vm_workloads, attributes below
Required:
    - name
    - recovery_vault_name
    - resource_group_name
    - workload_type
    - protection_policy (block):
        - backup (required, block):
            - frequency (optional)
            - frequency_in_minutes (optional)
            - time (optional)
            - weekdays (optional)
        - policy_type (required)
        - retention_daily (optional, block):
            - count (required)
        - retention_monthly (optional, block):
            - count (required)
            - format_type (required)
            - monthdays (optional)
            - weekdays (optional)
            - weeks (optional)
        - retention_weekly (optional, block):
            - count (required)
            - weekdays (required)
        - retention_yearly (optional, block):
            - count (required)
            - format_type (required)
            - monthdays (optional)
            - months (required)
            - weekdays (optional)
            - weeks (optional)
        - simple_retention (optional, block):
            - count (required)
    - settings (block):
        - compression_enabled (optional)
        - time_zone (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                = string
    recovery_vault_name = string
    resource_group_name = string
    workload_type       = string
    protection_policy = list(object({
      backup = object({
        frequency            = optional(string)
        frequency_in_minutes = optional(number)
        time                 = optional(string)
        weekdays             = optional(set(string))
      })
      policy_type = string
      retention_daily = optional(object({
        count = number
      }))
      retention_monthly = optional(object({
        count       = number
        format_type = string
        monthdays   = optional(set(number))
        weekdays    = optional(set(string))
        weeks       = optional(set(string))
      }))
      retention_weekly = optional(object({
        count    = number
        weekdays = set(string)
      }))
      retention_yearly = optional(object({
        count       = number
        format_type = string
        monthdays   = optional(set(number))
        months      = set(string)
        weekdays    = optional(set(string))
        weeks       = optional(set(string))
      }))
      simple_retention = optional(object({
        count = number
      }))
    }))
    settings = object({
      compression_enabled = optional(bool)
      time_zone           = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        length(v.protection_policy) >= 1
      )
    ])
    error_message = "Each protection_policy list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        can(regex("^[a-zA-Z][-\\da-zA-Z]{2,149}$", v.name))
      )
    ])
    error_message = "must be between 3 and 150 characters in length and start with letters and contains only letters, numbers or hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (contains(["Differential", "Full", "Incremental", "Log"], item.policy_type))])
      )
    ])
    error_message = "must be one of: Differential, Full, Incremental, Log"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.backup.frequency == null || (contains(["Daily", "Weekly"], item.backup.frequency)))])
      )
    ])
    error_message = "must be one of: Daily, Weekly"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.backup.frequency_in_minutes == null || (contains([15, 30, 60, 120, 240, 480, 720, 1440], item.backup.frequency_in_minutes)))])
      )
    ])
    error_message = "must be one of: 15, 30, 60, 120, 240, 480, 720, 1440"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.backup.time == null || (can(regex("^([01][0-9]|[2][0-3]):([03][0])$", item.backup.time))))])
      )
    ])
    error_message = "Time of day must match the format HH:mm where HH is 00-23 and mm is 00 or 30"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_daily == null || (item.retention_daily.count >= 7 && item.retention_daily.count <= 9999))])
      )
    ])
    error_message = "must be between 7 and 9999"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_weekly == null || (item.retention_weekly.count >= 1 && item.retention_weekly.count <= 5163))])
      )
    ])
    error_message = "must be between 1 and 5163"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_monthly == null || (item.retention_monthly.count >= 1 && item.retention_monthly.count <= 1188))])
      )
    ])
    error_message = "must be between 1 and 1188"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_monthly == null || (contains(["Daily", "Weekly"], item.retention_monthly.format_type)))])
      )
    ])
    error_message = "must be one of: Daily, Weekly"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_monthly == null || (item.retention_monthly.monthdays == null || (alltrue([for x in item.retention_monthly.monthdays : x >= 0 && x <= 28]))))])
      )
    ])
    error_message = "must be between 0 and 28"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_monthly == null || (item.retention_monthly.weeks == null || (alltrue([for x in item.retention_monthly.weeks : contains(["First", "Second", "Third", "Fourth", "Last"], x)]))))])
      )
    ])
    error_message = "must be one of: First, Second, Third, Fourth, Last"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_yearly == null || (item.retention_yearly.count >= 1 && item.retention_yearly.count <= 99))])
      )
    ])
    error_message = "must be between 1 and 99"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_yearly == null || (contains(["Daily", "Weekly"], item.retention_yearly.format_type)))])
      )
    ])
    error_message = "must be one of: Daily, Weekly"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_yearly == null || (item.retention_yearly.monthdays == null || (alltrue([for x in item.retention_yearly.monthdays : x >= 0 && x <= 28]))))])
      )
    ])
    error_message = "must be between 0 and 28"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.retention_yearly == null || (item.retention_yearly.weeks == null || (alltrue([for x in item.retention_yearly.weeks : contains(["First", "Second", "Third", "Fourth", "Last"], x)]))))])
      )
    ])
    error_message = "must be one of: First, Second, Third, Fourth, Last"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        alltrue([for item in v.protection_policy : (item.simple_retention == null || (item.simple_retention.count >= 7 && item.simple_retention.count <= 35))])
      )
    ])
    error_message = "must be between 7 and 35"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        length(v.settings.time_zone) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.backup_policy_vm_workloads : (
        contains(["SQLDataBase", "SAPHanaDatabase"], v.workload_type)
      )
    ])
    error_message = "must be one of: SQLDataBase, SAPHanaDatabase"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

