variable "ibmcloud_api_key" {
  type        = string
  description = "The IBM Cloud API key this account authenticates to"
  sensitive   = true
}

variable "existing_sm_instance_crn" {
  type        = string
  description = "The CRN of an existing Vault Dedicated Secrets Manager instance."
}

variable "endpoint_type" {
  type        = string
  description = "The type of endpoint (public or private) to connect to the Secrets Manager API. The Terraform provider uses this endpoint type to interact with the Secrets Manager API."
  default     = "public"
  validation {
    condition     = contains(["public", "private"], var.endpoint_type)
    error_message = "The specified `endpoint_type` is not valid. Possible values are `public` or `private`."
  }
}

variable "hsm_destination" {
  type = object({
    name        = string
    vendor      = optional(string, "thales_luna")
    description = optional(string)
  })
  description = "The HSM destination to create. `vendor` must be `thales_luna`. Quota: 1 destination per vendor per instance."
}

variable "hsm_paths" {
  type = map(object({
    name                                = string
    description                         = optional(string)
    private_path_service_gateway_crn    = string
    private_path_service_gateway_policy = optional(string, "permit")
  }))
  description = "HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the instance region. The gateway policy is `permit` (default) or `review`."
}

variable "hsm_server_ca_certificates" {
  type        = map(string)
  description = "The PEM server CA certificate of each path, keyed like `hsm_paths`. It is uploaded and activated for the path."
}

variable "hsm_path_poll_timeout_seconds" {
  type        = number
  description = "Maximum time, in seconds, to wait for each path to complete. With the `review` policy, approve the connection within this time, or approve it and run the apply again."
  default     = 900
}

variable "hsm_path_poll_interval_seconds" {
  type        = number
  description = "The number of seconds between two health checks of a path."
  default     = 20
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
  description = "HA groups of HSM partitions, keyed by a short name. `group_label` and `group_serial` cannot be changed later."
  default     = {}
}
