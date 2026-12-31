variable "existing_sm_instance_crn" {
  type        = string
  description = "The CRN of an existing Vault Dedicated Secrets Manager instance to attach the on-premises HSM destination to."

  validation {
    condition     = can(regex("^crn:v1:[^:]*:[^:]*:secrets-manager:[^:]+:[^:]+:[^:]+::?$", var.existing_sm_instance_crn))
    error_message = "The value of `existing_sm_instance_crn` must be a valid Secrets Manager instance CRN."
  }
}

variable "endpoint_type" {
  type        = string
  description = "The type of endpoint (public or private) to connect to the Secrets Manager API. The Terraform provider uses this endpoint type to interact with the Secrets Manager API."
  default     = "public"
  validation {
    condition     = contains(["public", "private"], var.endpoint_type)
    error_message = "The specified `endpoint_type` is not valid. Possible values are `public` or `private`."
  }

  validation {
    condition     = !(var.endpoint_type == "public" && try(jsondecode(data.ibm_resource_instance.sm_instance.parameters_json)["allowed_network"], null) == "private-only")
    error_message = "The Secrets Manager instance `allowed_network` is `private-only`, so `endpoint_type` must be `private`. It is not allowed to have conflicting `endpoint_type` and `allowed_network` values."
  }
}

variable "destination" {
  type = object({
    name        = string
    vendor      = optional(string, "thales_luna")
    description = optional(string)
  })
  description = "The HSM destination to create. Only the `thales_luna` vendor is supported. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#creating-hsm-destination)"

  validation {
    condition     = var.destination.vendor == "thales_luna"
    error_message = "The `vendor` value in `destination` must be `thales_luna`."
  }
}

variable "paths" {
  type = map(object({
    name                                = string
    description                         = optional(string)
    private_path_service_gateway_crn    = string
    private_path_service_gateway_policy = optional(string, "permit")
  }))
  description = "HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the instance region. The gateway policy is `permit` (default) or `review`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#adding-hsm-paths)"

  validation {
    condition     = alltrue([for path in var.paths : can(regex("^crn:v1:[^:]*:[^:]*:is:[^:]*:[^:]*::private-path-service-gateway:[^:]+$", path.private_path_service_gateway_crn))])
    error_message = "Each `private_path_service_gateway_crn` in `paths` must be a valid Private Path service gateway CRN, for example `crn:v1:bluemix:public:is:us-south:a/<account-id>::private-path-service-gateway:<gateway-id>`."
  }

  validation {
    condition     = alltrue([for path in var.paths : split(":", path.private_path_service_gateway_crn)[5] == split(":", var.existing_sm_instance_crn)[5]])
    error_message = "Each Private Path service gateway in `paths` must be in the same region as the Secrets Manager instance. Cross-region connections are not supported."
  }
}

variable "server_ca_certificates" {
  type        = map(string)
  description = "The PEM server CA certificate of each path, keyed like `paths`. It is uploaded and activated for the path. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#adding-server-ca)"
  validation {
    condition     = toset(keys(var.server_ca_certificates)) == toset(keys(var.paths))
    error_message = "The keys of `server_ca_certificates` must be the same as the keys of `paths`."
  }
}

variable "path_poll_timeout_seconds" {
  type        = number
  description = "Maximum time, in seconds, to wait for each path to complete. With the `review` policy, approve the connection within this time, or approve it and run the apply again."
  default     = 900

  validation {
    condition     = var.path_poll_timeout_seconds > 0
    error_message = "The `path_poll_timeout_seconds` value must be greater than 0."
  }
}

variable "path_poll_interval_seconds" {
  type        = number
  description = "The number of seconds between two health checks of a path."
  default     = 20

  validation {
    condition     = var.path_poll_interval_seconds > 0
    error_message = "The `path_poll_interval_seconds` value must be greater than 0."
  }
}

variable "client_certificate" {
  type = object({
    name        = string
    signed_cert = optional(string)
  })
  description = "Client certificate for the HSM. Leave `signed_cert` unset on the first apply, sign the CSR output with the partition CA, then set it and apply again. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#signing-csr-registering-client-hsm)"
}

variable "ha_groups" {
  type = map(object({
    name           = string
    group_label    = string
    group_serial   = string
    member_serials = list(string)
  }))
  description = "HA groups of HSM partitions, keyed by a short name. `group_label` and `group_serial` cannot be changed later. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#creating-hsm-ha-groups)"
  default     = {}

  validation {
    condition     = length(var.ha_groups) <= 20
    error_message = "A maximum of 20 HA groups can be set in `ha_groups`."
  }

  validation {
    condition = alltrue([
      for group in var.ha_groups :
      length(group.member_serials) >= 1 && length(group.member_serials) <= 100 &&
      length(distinct(group.member_serials)) == length(group.member_serials) &&
      alltrue([for serial in concat([group.group_serial], group.member_serials) : can(regex("^[0-9]+$", serial))])
    ])
    error_message = "Each group in `ha_groups` needs a numeric `group_serial` and 1 to 100 unique, numeric `member_serials`."
  }
}
