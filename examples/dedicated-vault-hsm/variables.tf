variable "ibmcloud_api_key" {
  type        = string
  description = "The IBM Cloud API key this account authenticates to"
  sensitive   = true
}

variable "prefix" {
  type        = string
  description = "Prefix for sm instance"
  default     = "sm-hsm"
}

variable "region" {
  type        = string
  description = "Region where resources will be created. The `dedicated` plan is only available in `us-south`, `eu-de` and `eu-fr2`."
  default     = "us-south"
}

variable "resource_group" {
  type        = string
  description = "An existing resource group name to use for this example, if unset a new resource group will be created"
  default     = null
}

variable "resource_tags" {
  type        = list(string)
  description = "Optional list of tags to be added to created resources"
  default     = []
}

variable "hsm_group_label" {
  type        = string
  description = "Label of the HA group created with LunaCM on the HSM client workstation. Must match the HA group exactly."
}

variable "hsm_group_serial" {
  type        = string
  description = "Serial of the HA group created with LunaCM, as reported by `hagroup listGroups`. Must match the HA group exactly."
}

variable "hsm_member_serials" {
  type        = list(string)
  description = "Serials of the member partitions of the HA group, as reported by `hagroup listGroups` in LunaCM."
}

variable "hsm_path_crn" {
  type        = string
  description = "CRN of the private path gateway through which the HSM is reached."
}

variable "hsm_server_ca_certificate" {
  type        = string
  description = "PEM-encoded Server CA certificate of the HSM."
}

variable "hsm_client_ca_cert" {
  type        = string
  description = "PEM certificate of the CA trusted by the HSM, used to sign the client certificate."
}

variable "hsm_client_ca_private_key" {
  type        = string
  description = "PEM private key of the CA trusted by the HSM. It is stored in the Terraform state."
  sensitive   = true
}
