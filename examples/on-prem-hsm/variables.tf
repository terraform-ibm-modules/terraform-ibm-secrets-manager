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

variable "destination_name" {
  type        = string
  description = "The name of the HSM destination."
  default     = "prod-hsm-destination"
}

variable "private_path_service_gateway_policy" {
  type        = string
  description = "The account policy to set on the Private Path service gateways. Possible values are `permit` or `review`."
  default     = "permit"
}

variable "private_path_service_gateway_crns" {
  type        = map(string)
  description = "The CRNs of the existing Private Path service gateways that expose the HSM appliances, keyed by a short name. The gateway ID used for the account policy is taken from the CRN."
}

variable "server_ca_certificate_paths" {
  type        = map(string)
  description = "The path to the PEM server CA certificate file of each HSM appliance, keyed by the same keys as `private_path_service_gateway_crns`."
}

variable "client_certificate_name" {
  type        = string
  description = "The name of the HSM client certificate."
  default     = "sm-hsm-client-cert"
}

variable "signed_client_certificate" {
  type        = string
  description = "The PEM client certificate returned after signing the CSR from the `hsm_client_certificate_csr` output. Leave as `null` for the first apply."
  default     = null
  sensitive   = true
}

variable "hsm_ha_groups" {
  type = map(object({
    name           = string
    group_label    = string
    group_serial   = string
    member_serials = list(string)
  }))
  description = "The HSM HA groups to configure, keyed by a short name. Leave as `{}` for the first apply. An HA group is required for the destination configuration to be applied."
  default     = {}
}
