##############################################################################
# Input Variables
#
# Limits are from https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform
# Rate limit: 5 create, update, build and apply requests per instance per minute (HTTP 429 when exceeded). If more resources are
# created at once, re-run the apply.
##############################################################################

variable "existing_sm_instance_crn" {
  type        = string
  description = "The CRN of an existing Vault Dedicated Secrets Manager instance to attach the on-premises HSM destination to."

  validation {
    condition     = can(regex("^crn:v1:[^:]*:[^:]*:secrets-manager:[^:]+:[^:]+:[^:]+::?$", var.existing_sm_instance_crn))
    error_message = "The value of `existing_sm_instance_crn` must be a valid Secrets Manager instance CRN."
  }
}

variable "destination" {
  type = object({
    name        = string
    vendor      = optional(string, "thales_luna")
    description = optional(string)
  })
  description = "The HSM destination to create. `vendor` must be `thales_luna`. Quota: 1 destination per vendor per instance."

  validation {
    condition     = var.destination.vendor == "thales_luna"
    error_message = "The `vendor` value in `destination` must be `thales_luna`."
  }
}

variable "private_path_service_gateway_policy" {
  type        = string
  description = "The account policy, `permit` or `review`, that is set on each Private Path service gateway in `paths` for the account of the destination. With `review`, each connection must be approved before its path completes."
  default     = "permit"

  validation {
    condition     = contains(["permit", "review"], var.private_path_service_gateway_policy)
    error_message = "The `private_path_service_gateway_policy` value must be `permit` or `review`."
  }
}

variable "paths" {
  type = map(object({
    name                             = string
    description                      = optional(string)
    private_path_service_gateway_crn = string
  }))
  description = "HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the provider region."

  validation {
    condition     = length(var.paths) >= 1 && length(var.paths) <= 20
    error_message = "Between 1 and 20 paths must be set in `paths`."
  }

  validation {
    condition     = alltrue([for path in var.paths : can(regex("^crn:v1:[^:]*:[^:]*:is:[^:]*:[^:]*::private-path-service-gateway:[^:]+$", path.private_path_service_gateway_crn))])
    error_message = "Each `private_path_service_gateway_crn` in `paths` must be a valid Private Path service gateway CRN, for example `crn:v1:bluemix:public:is:us-south:a/<account-id>::private-path-service-gateway:<gateway-id>`."
  }
}

variable "server_ca_certificates" {
  type        = map(list(string))
  description = "PEM server CA certificates for each path, keyed like `paths`. The first certificate in each list is activated, so changing the order changes the active CA."

  validation {
    condition     = toset(keys(var.server_ca_certificates)) == toset(keys(var.paths))
    error_message = "The keys of `server_ca_certificates` must be the same as the keys of `paths`."
  }

  validation {
    condition     = alltrue([for certificates in var.server_ca_certificates : length(certificates) >= 1 && length(certificates) <= 10])
    error_message = "Each path in `server_ca_certificates` must have between 1 and 10 certificates."
  }
}

variable "path_build_wait_duration" {
  type        = string
  description = "How long to wait after the path builds are requested, as a number followed by `s`, `m` or `h`. The destination can only be applied once at least one path is `completed`. Use a longer value if the paths take longer."
  default     = "300s"

  validation {
    condition     = can(regex("^[0-9]+(s|m|h)$", var.path_build_wait_duration))
    error_message = "The `path_build_wait_duration` value must be a number followed by `s`, `m` or `h`, for example `300s`."
  }
}

variable "client_certificate" {
  type = object({
    name        = string
    signed_cert = optional(string)
  })
  description = "Client certificate for the HSM. Leave `signed_cert` unset on the first apply, sign the CSR output with the partition CA, then set it and apply again."
}

variable "ha_groups" {
  type = map(object({
    name           = string
    group_label    = string
    group_serial   = string
    member_serials = list(string)
  }))
  description = "HA groups, keyed by a short name. The destination is applied once `signed_cert` and at least one group are set and a path is `completed`."
  default     = {}

  validation {
    condition     = length(var.ha_groups) <= 20
    error_message = "At most 20 HA groups can be set in `ha_groups`."
  }
}
