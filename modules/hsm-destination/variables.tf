##############################################################################
# Input Variables
##############################################################################

variable "existing_sm_instance_guid" {
  type        = string
  description = "GUID of an existing Secrets Manager Vault Dedicated instance."
}

variable "existing_sm_instance_region" {
  type        = string
  description = "Region of the existing Secrets Manager instance."
}

variable "destination_name" {
  type        = string
  description = "Name of the HSM destination."
}

variable "destination_description" {
  type        = string
  description = "Optional description of the HSM destination."
  default     = null
}

variable "vendor" {
  type        = string
  description = "HSM vendor. Immutable after creation."
  default     = "thales_luna"
  validation {
    condition     = contains(["thales_luna"], var.vendor)
    error_message = "The only supported value for `vendor` is `thales_luna`."
  }
}

variable "ha_group" {
  type = object({
    name           = string
    description    = optional(string)
    group_label    = string
    group_serial   = string
    member_serials = list(string)
  })
  description = "HA group of the HSM destination. The HA group must first be created in the Thales Luna HSM with LunaCM on the HSM client workstation ([Learn more](https://thalesdocs.com/gphsm/luna/7/docs/network/Content/admin_partition/ha/setup.htm)). Use the exact `group_label`, `group_serial` and `member_serials` (member partition serials) that LunaCM reports for that group, for example with `hagroup listGroups`. `group_label` and `group_serial` can not be changed after creation: a wrong value means the HA group is destroyed and recreated."
}

variable "paths" {
  type = map(object({
    crn         = string
    description = optional(string)
    server_ca = object({
      name        = string
      description = optional(string)
      certificate = string
    })
  }))
  description = "Map of HSM paths, keyed by path name. Each path needs the CRN of the private path gateway used to reach the HSM, and the PEM Server CA certificate of that HSM. The Server CA is activated and the path is built."
  validation {
    condition     = length(var.paths) > 0
    error_message = "At least one path must be provided."
  }
}

variable "client_certificate" {
  type = object({
    name        = string
    description = optional(string)
    signing_ca = optional(object({
      cert_pem              = string
      validity_period_hours = optional(number, 8760)
    }))
    signed_cert = optional(string)
  })
  description = "Client certificate of the HSM destination. Set `signing_ca` to the PEM certificate of the CA trusted by the HSM, and `signing_ca_private_key` to its private key: the CSR is signed and the certificate is activated in the same apply. If the CA key can not be given to Terraform, set `signed_cert` to a certificate signed outside of Terraform instead (the CSR is in the `client_certificate_csr` output)."
  validation {
    condition     = !(var.client_certificate.signing_ca != null && var.client_certificate.signed_cert != null)
    error_message = "Set only one of `client_certificate.signing_ca` or `client_certificate.signed_cert`."
  }
}

variable "apply_destination" {
  type        = bool
  description = "Whether to apply the destination configuration to the Vault instance. Takes effect only when the client certificate is activated (`signing_ca` or `signed_cert` is set)."
  default     = true
}

variable "run_path_health_check" {
  type        = bool
  description = "Whether to run a health check on every path after it is built."
  default     = false
}

variable "signing_ca_private_key" {
  type        = string
  description = "PEM private key of the CA in `client_certificate.signing_ca`. Required when `signing_ca` is set. It is stored in the Terraform state."
  sensitive   = true
  default     = null
  validation {
    condition     = var.client_certificate.signing_ca == null || var.signing_ca_private_key != null
    error_message = "`signing_ca_private_key` is required when `client_certificate.signing_ca` is set."
  }
}
