##############################################################################
# Input Variables
##############################################################################

variable "existing_sm_instance_crn" {
  type        = string
  description = "The CRN of an existing Vault Dedicated Secrets Manager instance to attach the on-premises HSM destination to."

  validation {
    condition     = can(regex("^crn:v1:[^:]*:[^:]*:secrets-manager:[^:]+:[^:]+:[^:]+::?$", var.existing_sm_instance_crn))
    error_message = "The value of `existing_sm_instance_crn` must be a valid Secrets Manager instance CRN."
  }
}

variable "hsm_config" {
  type = object({
    destination_name        = string
    destination_description = optional(string)

    private_path_service_gateway_policy = optional(string, "permit")

    paths = map(object({
      name                             = string
      description                      = optional(string)
      private_path_service_gateway_crn = string
      server_ca_certificate            = string
    }))

    client_certificate = object({
      name        = string
      signed_cert = optional(string)
    })

    path_build_wait_duration = optional(string, "300s")

    ha_groups = optional(map(object({
      name           = string
      group_label    = string
      group_serial   = string
      member_serials = list(string)
    })), {})
  })
  description = "The on-premises HSM configuration. See the root module `hsm_config` input for a description of each field."

  validation {
    condition     = alltrue([for path in var.hsm_config.paths : can(regex("^crn:v1:[^:]*:[^:]*:is:[^:]*:[^:]*::private-path-service-gateway:[^:]+$", path.private_path_service_gateway_crn))])
    error_message = "Each `private_path_service_gateway_crn` in `hsm_config.paths` must be a valid Private Path service gateway CRN, for example `crn:v1:bluemix:public:is:us-south:a/<account-id>::private-path-service-gateway:<gateway-id>`."
  }

  validation {
    condition     = can(regex("^[0-9]+(s|m|h)$", var.hsm_config.path_build_wait_duration))
    error_message = "The `path_build_wait_duration` value must be a number followed by `s`, `m` or `h`, for example `300s`."
  }

  validation {
    condition     = contains(["permit", "review"], var.hsm_config.private_path_service_gateway_policy)
    error_message = "The `private_path_service_gateway_policy` value must be `permit` or `review`."
  }
}
