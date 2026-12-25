variable "ibmcloud_api_key" {
  type        = string
  description = "The IBM Cloud API key this account authenticates to"
  sensitive   = true
}

variable "region" {
  type        = string
  description = "Region of the existing Vault Dedicated instance. The `dedicated` plan is only available in `us-south`, `eu-de` and `eu-fr2`."
  default     = "us-south"
}

variable "existing_sm_instance_crn" {
  type        = string
  description = "The CRN of an existing Vault Dedicated Secrets Manager instance."
}

variable "hsm_destination" {
  type = object({
    name        = string
    vendor      = optional(string, "thales_luna")
    description = optional(string)
  })
  description = "The HSM destination to create. `vendor` must be `thales_luna`. Quota: 1 destination per vendor per instance."

  validation {
    condition     = var.hsm_destination.vendor == "thales_luna"
    error_message = "The `vendor` value in `hsm_destination` must be `thales_luna`."
  }
}

variable "hsm_private_path_service_gateway_policy" {
  type        = string
  description = "The account policy, `permit` or `review`, that is set on each Private Path service gateway in `hsm_paths` for the account of the destination. With `review`, each connection must be approved before its path completes."
  default     = "permit"

  validation {
    condition     = contains(["permit", "review"], var.hsm_private_path_service_gateway_policy)
    error_message = "The `hsm_private_path_service_gateway_policy` value must be `permit` or `review`."
  }
}

variable "hsm_paths" {
  type = map(object({
    name                             = string
    description                      = optional(string)
    private_path_service_gateway_crn = string
  }))
  description = "HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the provider region."

  validation {
    condition     = length(var.hsm_paths) >= 1 && length(var.hsm_paths) <= 20
    error_message = "Between 1 and 20 paths must be set in `hsm_paths` when `enable_hsm` is `true`."
  }
}

variable "hsm_server_ca_certificates" {
  type        = map(list(string))
  description = "PEM server CA certificates for each path, keyed like `hsm_paths`. The first certificate in each list is activated, so changing the order changes the active CA."

  validation {
    condition     = toset(keys(var.hsm_server_ca_certificates)) == toset(keys(var.hsm_paths))
    error_message = "The keys of `hsm_server_ca_certificates` must be the same as the keys of `hsm_paths`."
  }

  validation {
    condition     = alltrue([for certificates in var.hsm_server_ca_certificates : length(certificates) >= 1 && length(certificates) <= 10])
    error_message = "Each path in `hsm_server_ca_certificates` must have between 1 and 10 certificates."
  }
}

variable "hsm_path_build_wait_duration" {
  type        = string
  description = "How long to wait after the path builds are requested, as a number followed by `s`, `m` or `h`. The destination can only be applied once at least one path is `completed`. Use a longer value if the paths take longer."
  default     = "300s"

  validation {
    condition     = can(regex("^[0-9]+(s|m|h)$", var.hsm_path_build_wait_duration))
    error_message = "The `hsm_path_build_wait_duration` value must be a number followed by `s`, `m` or `h`, for example `300s`."
  }
}

variable "hsm_client_certificate" {
  type = object({
    name        = string
    signed_cert = optional(string)
  })
  description = "Client certificate for the HSM. Leave `signed_cert` unset on the first apply, sign the CSR output with the partition CA, then set it and apply again."
}

variable "hsm_ha_groups" {
  type = map(object({
    name           = string
    group_label    = string
    group_serial   = string
    member_serials = list(string)
  }))
  description = "HA groups, keyed by a short name. The destination is applied once `signed_cert` and at least one group are set and a path is `completed`."
  default     = {}

  validation {
    condition     = length(var.hsm_ha_groups) <= 20
    error_message = "At most 20 HA groups can be set in `hsm_ha_groups`."
  }
}
