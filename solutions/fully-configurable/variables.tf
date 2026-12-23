########################################################################################################################
# Common variables
########################################################################################################################

variable "ibmcloud_api_key" {
  type        = string
  description = "The IBM Cloud API key used to provision resources."
  sensitive   = true
}

variable "provider_visibility" {
  description = "Set the visibility value for the IBM terraform provider. Supported values are `public`, `private`, `public-and-private`. [Learn more](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/guides/custom-service-endpoints)."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["public", "private", "public-and-private"], var.provider_visibility)
    error_message = "Invalid visibility option. Allowed values are 'public', 'private', or 'public-and-private'."
  }
}

variable "existing_resource_group_name" {
  type        = string
  description = "The name of an existing resource group to provision the resources."
  default     = "Default"
}

variable "region" {
  type        = string
  description = "The region to provision all resources in. [Learn more](https://terraform-ibm-modules.github.io/documentation/#/region) about how to select different regions for different services."
  default     = "us-south"
}

variable "prefix" {
  type        = string
  description = "The prefix to add to all resources that this solution creates (e.g `prod`, `test`, `dev`). To skip using a prefix, set this value to null or an empty string. [Learn more](https://terraform-ibm-modules.github.io/documentation/#/prefix.md)."

  validation {
    condition = var.prefix == null || var.prefix == "" ? true : alltrue([
      can(regex("^[a-z][-a-z0-9]*[a-z0-9]$", var.prefix)), length(regexall("--", var.prefix)) == 0
    ])
    error_message = "Prefix must begin with a lowercase letter and may contain only lowercase letters, digits, and hyphens '-'. It must not end with a hyphen('-'), and cannot contain consecutive hyphens ('--')."
  }

  validation {
    condition     = var.prefix == null || var.prefix == "" ? true : length(var.prefix) <= 16
    error_message = "Prefix must not exceed 16 characters."
  }
}

########################################################################################################################
# Secrets Manager
########################################################################################################################

variable "secrets_manager_instance_name" {
  type        = string
  description = "The name to give the Secrets Manager instance provisioned by this solution. If a prefix input variable is specified, it is added to the value in the `<prefix>-value` format. Applies only if `existing_secrets_manager_crn` is not provided."
  default     = "secrets-manager"
}

variable "existing_secrets_manager_crn" {
  type        = string
  description = "The CRN of an existing Secrets Manager instance. If not supplied, a new instance is created."
  default     = null
}

variable "service_plan" {
  type        = string
  description = "The pricing plan to use when provisioning a Secrets Manager instance. Possible values: `standard`, `trial`, `dedicated`. You can create only one Trial instance of Secrets Manager per account. Before you can create a new Trial instance, you must delete the existing Trial instance and its reclamation. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-create-instance&interface=ui#upgrade-instance-standard)."
  validation {
    condition     = var.existing_secrets_manager_crn == null ? contains(["standard", "trial", "dedicated"], var.service_plan) : true
    error_message = "Only 'standard', 'trial' and 'dedicated' are allowed values for 'service_plan'. Applies only if not providing a value for the 'existing_secrets_manager_crn' input."
  }
  validation {
    condition     = !(var.existing_secrets_manager_crn == null && var.service_plan == "dedicated") || (var.existing_event_notifications_instance_crn == null || var.existing_event_notifications_instance_crn == "")
    error_message = "Event Notifications is not supported with the 'dedicated' plan. Set 'existing_event_notifications_instance_crn' to null."
  }
}

variable "skip_secrets_manager_iam_auth_policy" {
  type        = bool
  description = "Whether to skip the creation of the IAM authorization policies required to enable the IAM credentials engine (if you are using an existing Secrets Manager instance, attempting to re-create can cause conflicts if the policies already exist). If set to false, policies will be created that grants the Secrets Manager instance 'Operator' access to the IAM identity service, and 'Groups Service Member Manage' access to the IAM groups service."
  default     = false
}

variable "secrets_manager_resource_tags" {
  type        = list(string)
  description = "Add user resource tags to the Secrets Manager instance to organize, track, and manage costs. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#tag-types). Applies only if `existing_secrets_manager_crn` is not provided."
  default     = []
}

variable "secrets_manager_access_tags" {
  type        = list(string)
  description = "Add access management tags to the Secrets Manager instance to control access. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#create-access-console). Applies only if `existing_secrets_manager_crn` is not provided."
  default     = []
}

variable "secrets_manager_endpoint_type" {
  type        = string
  description = "The type of endpoint (public or private) to connect to the Secrets Manager API. The Terraform provider uses this endpoint type to interact with the Secrets Manager API and configure Event Notifications."
  default     = "private"
  validation {
    condition     = contains(["public", "private"], var.secrets_manager_endpoint_type)
    error_message = "The specified service endpoint is not a valid selection!"
  }
}

variable "allowed_network" {
  type        = string
  description = "The types of service endpoints to set on the Secrets Manager instance. Possible values are `private-only` or `public-and-private`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-endpoints#service-endpoints)."
  default     = "private-only"
  validation {
    condition     = contains(["private-only", "public-and-private"], var.allowed_network)
    error_message = "The specified allowed_network is not a valid selection!"
  }
}

variable "secret_groups" {
  type = list(object({
    secret_group_name        = string
    secret_group_description = optional(string)
    create_access_group      = optional(bool, true)
    access_group_name        = optional(string)
    access_group_roles       = optional(list(string), ["SecretsReader"])
    access_group_tags        = optional(list(string))
  }))
  description = "Secret Manager secret group and access group configurations. If a prefix input variable is specified, it is added to the `access_group_name` value in the `<prefix>-value` format. If you do not wish to create any groups, set the value to `[]`. [Learn more](https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/solutions/fully-configurable/provisioning_secrets_groups.md)."
  nullable    = false
  default = [
    {
      secret_group_name        = "General"
      secret_group_description = "A general purpose secrets group with an associated access group which has a secrets reader role"
      create_access_group      = true
      access_group_name        = "general-secrets-group-access-group"
      access_group_roles       = ["SecretsReader"]
    }
  ]
  validation {
    error_message = "The name of the secret group cannot be null or empty string."
    condition = length([
      for group in var.secret_groups :
      true if(group.secret_group_name == "" || group.secret_group_name == null)
    ]) == 0
  }
  validation {
    error_message = "When creating an access group, a list of roles must be specified."
    condition = length([
      for group in var.secret_groups :
      true if(group.create_access_group && group.access_group_roles == null)
    ]) == 0
  }
}


########################################################################################################################
# On-premises HSM
########################################################################################################################

variable "enable_hsm" {
  type        = bool
  description = "Set to `true` to connect a Vault Dedicated instance to on-premises Thales Luna HSMs. Requires `hsm_destination`, `hsm_paths`, `hsm_server_ca_certificates` and `hsm_client_certificate`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform)."
  default     = false

  validation {
    condition     = !var.enable_hsm || var.existing_secrets_manager_crn != null || var.service_plan == "dedicated"
    error_message = "On-premises HSM is only supported with Vault Dedicated. Set `service_plan` to `dedicated` or pass the CRN of an existing Vault Dedicated instance in `existing_secrets_manager_crn`."
  }
}

variable "hsm_destination" {
  type = object({
    name        = string
    vendor      = optional(string, "thales_luna")
    description = optional(string)
  })
  description = "The HSM destination to create. `vendor` must be `thales_luna`. Quota: 1 destination per vendor per instance."
  default     = null

  validation {
    condition     = !var.enable_hsm || var.hsm_destination != null
    error_message = "A value must be passed for `hsm_destination` when `enable_hsm` is `true`."
  }

  validation {
    condition     = var.hsm_destination == null ? true : var.hsm_destination.vendor == "thales_luna"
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
  default     = {}

  validation {
    condition     = !var.enable_hsm || length(var.hsm_paths) >= 1
    error_message = "At least one path must be set in `hsm_paths` when `enable_hsm` is `true`."
  }
}

variable "hsm_server_ca_certificates" {
  type        = map(list(string))
  description = "PEM server CA certificates for each path, keyed like `hsm_paths`. The first certificate in each list is activated, so changing the order changes the active CA."
  default     = {}

  validation {
    condition     = !var.enable_hsm || toset(keys(var.hsm_server_ca_certificates)) == toset(keys(var.hsm_paths))
    error_message = "The keys of `hsm_server_ca_certificates` must be the same as the keys of `hsm_paths`."
  }

  validation {
    condition     = alltrue([for certificates in var.hsm_server_ca_certificates : length(certificates) >= 1])
    error_message = "Each path in `hsm_server_ca_certificates` must have at least one certificate."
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
  default     = null

  validation {
    condition     = !var.enable_hsm || var.hsm_client_certificate != null
    error_message = "A value must be passed for `hsm_client_certificate` when `enable_hsm` is `true`."
  }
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
}

########################################################################################################################
# Key Protect
########################################################################################################################

variable "skip_secrets_manager_kms_iam_auth_policy" {
  type        = bool
  description = "Set to true to skip the creation of an IAM authorization policy that permits all Secrets Manager instances in the resource group to read the encryption key from the KMS instance. If set to false, pass in a value for the KMS instance in the `existing_kms_instance_crn` variable. If a value is specified for `ibmcloud_kms_api_key`, the policy is created in the KMS account."
  default     = false
}

variable "existing_secrets_manager_kms_key_crn" {
  type        = string
  description = "The CRN of a Key Protect key to use for Secrets Manager. If not specified, a key ring and key are created."
  default     = null
}

########################################################################################################################
# KMS properties required when creating an encryption key, rather than passing an existing key CRN.
########################################################################################################################

variable "kms_encryption_enabled" {
  type        = bool
  description = "Set to true to enable Secrets Manager Secrets Encryption using customer managed keys. When set to true, a value must be passed for either `existing_kms_instance_crn` or `existing_secrets_manager_kms_key_crn`. Cannot be set to true if passing a value for `existing_secrets_manager_crn`."
  default     = false

  validation {
    condition     = var.existing_secrets_manager_kms_key_crn != null ? var.kms_encryption_enabled : true
    error_message = "If passing a value for 'existing_secrets_manager_kms_key_crn', you should set 'kms_encryption_enabled' to true."
  }

  validation {
    condition     = var.kms_encryption_enabled ? ((var.existing_kms_instance_crn != null || var.existing_secrets_manager_kms_key_crn != null) ? true : false) : true
    error_message = "Either 'existing_kms_instance_crn' or `existing_secrets_manager_kms_key_crn` is required if 'kms_encryption_enabled' is set to true."
  }
}

variable "existing_kms_instance_crn" {
  type        = string
  default     = null
  description = "The CRN of the Key Protect instance. Required only if `existing_secrets_manager_crn` or `existing_secrets_manager_kms_key_crn` is not specified. If the KMS instance is in a different account you must also provide a value for `ibmcloud_kms_api_key`."

  validation {
    condition = anytrue([
      can(regex("^crn:(.*:){3}(kms|hs-crypto):(.*:){2}[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}::$", var.existing_kms_instance_crn)),
      var.existing_kms_instance_crn == null,
    ])
    error_message = "The provided KMS instance CRN in the input 'existing_kms_instance_crn' is not valid."
  }
}

variable "kms_endpoint_type" {
  type        = string
  description = "The endpoint for communicating with the Key Protect instance. Possible values: `public`, `private`. Applies only if `existing_secrets_manager_kms_key_crn` is not specified."
  default     = "private"
  validation {
    condition     = can(regex("^(public|private)$", var.kms_endpoint_type))
    error_message = "The kms_endpoint_type value must be 'public' or 'private'."
  }
}

variable "kms_key_ring_name" {
  type        = string
  default     = "secrets-manager-key-ring"
  description = "The name for the new key ring to store the key. Applies only if `existing_secrets_manager_kms_key_crn` is not specified. If a prefix input variable is passed, it is added to the value in the `<prefix>-value` format. ."
}

variable "kms_key_name" {
  type        = string
  default     = "secrets-manager-key"
  description = "The name for the new root key. Applies only if `existing_secrets_manager_kms_key_crn` is not specified. If a prefix input variable is passed, it is added to the value in the `<prefix>-value` format."
}

variable "ibmcloud_kms_api_key" {
  type        = string
  description = "The IBM Cloud API key that can create a root key and key ring in the key management service (KMS) instance. If not specified, the 'ibmcloud_api_key' variable is used. Specify this key if the instance in `existing_kms_instance_crn` is in an account that's different from the Secrets Manager instance. Leave this input empty if the same account owns both instances."
  sensitive   = true
  default     = null
}

########################################################################################################################
# Event Notifications
########################################################################################################################

variable "existing_event_notifications_instance_crn" {
  type        = string
  description = "The CRN of the Event Notifications service used to enable lifecycle notifications for your Secrets Manager instance."
  default     = null
}

variable "skip_secrets_manager_event_notifications_iam_auth_policy" {
  type        = bool
  description = "If set to true, this skips the creation of a service to service authorization from Secrets Manager to Event Notifications. If false, the service to service authorization is created."
  default     = false
}

variable "event_notifications_email_list" {
  type        = list(string)
  description = "The list of email address to target out when Secrets Manager triggers an event"
  default     = []
}

variable "event_notifications_from_email" {
  type        = string
  description = "The email address used to send any Secrets Manager event coming via Event Notifications"
  default     = "compliancealert@ibm.com"
}

variable "event_notifications_reply_to_email" {
  type        = string
  description = "The email address specified in the 'reply_to' section for any Secret Manager event coming via Event Notifications"
  default     = "no-reply@ibm.com"
}

##############################################################
# Context-based restriction (CBR)
##############################################################

variable "secrets_manager_cbr_rules" {
  type = list(object({
    description = string
    account_id  = string
    rule_contexts = list(object({
      attributes = optional(list(object({
        name  = string
        value = string
    }))) }))
    enforcement_mode = string
    operations = optional(list(object({
      api_types = list(object({
        api_type_id = string
      }))
    })))
  }))
  description = "(Optional, list) List of CBR rules to create. [Learn more](https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/blob/main/solutions/fully-configurable/DA-cbr_rules.md)"
  default     = []
  # Validation happens in the rule module
}
