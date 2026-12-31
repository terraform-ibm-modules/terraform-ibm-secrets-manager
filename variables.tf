##############################################################################
# Input Variables
##############################################################################
variable "resource_group_id" {
  type        = string
  description = "The ID of the resource group that contains the Secrets Manager instance."
}

variable "region" {
  type        = string
  description = "The region where the instance is created. Not required if passing a value for `existing_sm_instance_crn`."
  default     = null
}

variable "secrets_manager_name" {
  type        = string
  description = "The name of the Secrets Manager instance to create"
}

variable "sm_service_plan" {
  type        = string
  description = "The Secrets Manager plan to provision. Possible values are `standard`, `trial` or `dedicated`. The `dedicated` plan provisions a Vault Dedicated (Vault Enterprise) instance that is configured with the HashiCorp Vault provider instead of the Secrets Manager API, so it does not support `secrets`, IAM credentials authorization policies or Event Notifications. See the `dedicated-vault` example. Not used if passing a value for `existing_sm_instance_crn`."
  default     = "standard"
  validation {
    condition     = var.existing_sm_instance_crn == null ? contains(["standard", "trial", "dedicated"], var.sm_service_plan) : true
    error_message = "The specified `sm_service_plan` is not valid. Possible values are `standard`, `trial` or `dedicated`."
  }
}

variable "skip_iam_authorization_policy" {
  type        = bool
  description = "Whether to skip creating the IAM authorization policies that are required to enable the IAM credentials engine. If set to `false`, policies are created that grant the Secrets Manager instance 'Operator' access to the IAM identity service, and 'Groups Service Member Manager' access to the IAM groups service."
  default     = false
}

variable "resource_tags" {
  type        = list(string)
  description = "Add user resource tags to the Secrets Manager instance to organize, track, and manage costs. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#tag-types)."
  default     = []

  validation {
    condition     = alltrue([for tag in var.resource_tags : can(regex("^[A-Za-z0-9 _\\-.:]{1,128}$", tag))])
    error_message = "Each resource tag must be 128 characters or less and may contain only A-Z, a-z, 0-9, spaces, underscore (_), hyphen (-), period (.), and colon (:)."
  }
}

variable "access_tags" {
  type        = list(string)
  description = "Add access management tags to the Secrets Manager instance to control access. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#create-access-console). Only applies when creating a new Secrets Manager instance. Access tags cannot be applied to existing instances via this module as it would replace any existing access tags."
  default     = []

  validation {
    condition = alltrue([
      for tag in var.access_tags : can(regex("[\\w\\-_\\.]+:[\\w\\-_\\.]+", tag)) && length(tag) <= 128
    ])
    error_message = "Tags must match the regular expression `\"[\\w\\-_\\.]+:[\\w\\-_\\.]+\"`. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#limits)."
  }

  validation {
    condition     = var.existing_sm_instance_crn == null || length(var.access_tags) == 0
    error_message = "Access tags can only be applied to newly created Secrets Manager instances. When using `existing_sm_instance_crn`, `access_tags` must be empty to prevent replacing existing access tags on the instance."
  }
}

variable "allowed_network" {
  type        = string
  description = "The types of service endpoints to set on the Secrets Manager instance. Possible values are `private-only` or `public-and-private`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-endpoints#service-endpoints)."
  default     = "public-and-private"
  validation {
    condition     = contains(["private-only", "public-and-private"], var.allowed_network)
    error_message = "The value is not valid. Possible values are `private-only` or `public-and-private`."
  }
}

variable "kms_encryption_enabled" {
  type        = bool
  description = "Set to `true` to control the encryption keys that are used to encrypt the data that you store in Secrets Manager. If set to `false`, the data that you store is encrypted at rest by using envelope encryption. For more details, go to  [About customer-managed keys](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-mng-data&interface=ui#about-encryption)."
  default     = false
}

variable "skip_kms_iam_authorization_policy" {
  type        = bool
  description = "Whether to skip creating the IAM authorization policies that are required to enable the IAM credentials engine. If set to false, policies are created that grant the Secrets Manager instance 'Operator' access to the IAM identity service, and 'Groups Service Member Manager' access to the IAM groups service."
  default     = false
}

variable "kms_key_crn" {
  type        = string
  description = "The root key CRN of a Key Protect key that you want to use for encryption. Only used if `kms_encryption_enabled` is set to `true`."
  default     = null

  validation {
    condition     = var.kms_key_crn != null && var.kms_encryption_enabled == false ? false : true
    error_message = "When passing values for `var.kms_key_crn`, you must set 'kms_encryption_enabled' to `true`. Otherwise, set 'kms_encryption_enabled' to `false` to use default encryption."
  }

  validation {
    condition     = var.existing_sm_instance_crn == null ? var.kms_encryption_enabled == true && var.kms_key_crn == null ? false : true : true
    error_message = "When setting `var.kms_encryption_enabled` to `true`, a value must be passed for `var.kms_key_crn`."
  }
}

variable "is_hpcs_key" {
  type        = bool
  description = "Set to `true` if the key provided through the `kms_key_crn` is a Hyper Protect Crypto Services key."
  default     = false
}

variable "existing_sm_instance_crn" {
  type        = string
  description = "An existing Secrets Manager instance CRN. If not provided, a new instance is created."
  default     = null

  validation {
    condition     = var.existing_sm_instance_crn == null && var.region == null ? false : true
    error_message = "When `existing_sm_instance_crn` is set to `null`, a value must be passed for `var.region`."
  }
}

##############################################################
# Context-based restriction (CBR)
##############################################################

variable "cbr_rules" {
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
  description = "The context-based restrictions rule to create. Only one rule is allowed."
  default     = []
  # Validation happens in the rule module
  validation {
    condition     = length(var.cbr_rules) <= 1
    error_message = "Only one CBR rule is allowed."
  }
}

##############################################################################
# Event Notification
##############################################################################

variable "skip_en_iam_authorization_policy" {
  type        = bool
  description = "Set to true to skip creating an IAM authorization policy that permits all Secrets Manager instances (scoped to the resource group) an 'Event Source Manager' role to the given Event Notifications instance passed in the `existing_en_instance_crn` input variable. No policy is created if `enable_event_notification` is set to `false`."
  default     = false
}

variable "enable_event_notification" {
  type        = bool
  default     = false
  description = "Set to true to enable lifecycle notifications for your Secrets Manager instance by connecting an Event Notifications service. When set to `true`, a value must be passed for `existing_en_instance_crn` and `existing_sm_instance_crn` must be set to `null`."

  validation {
    condition     = var.enable_event_notification == true && var.existing_en_instance_crn == null ? false : true
    error_message = "When setting `var.enable_event_notification` to `true`, a value must be passed for `var.existing_en_instance_crn`."
  }

  validation {
    condition     = !(var.existing_sm_instance_crn == null && var.sm_service_plan == "dedicated") || var.enable_event_notification == false
    error_message = "Event Notifications is not supported with the `dedicated` plan. Set `var.enable_event_notification` to `false`."
  }
}

variable "existing_en_instance_crn" {
  type        = string
  default     = null
  description = "The CRN of the Event Notifications service to enable lifecycle notifications for your Secrets Manager instance."
}

variable "endpoint_type" {
  type        = string
  description = "The type of endpoint (public or private) to connect to the Secrets Manager API. The Terraform provider uses this endpoint type to interact with the Secrets Manager API and configure Event Notifications."
  default     = "public"
  validation {
    condition     = contains(["public", "private"], var.endpoint_type)
    error_message = "The specified `endpoint_type` is not valid. Possible values are `public` or `private`."
  }

  validation {
    condition     = var.endpoint_type == "public" && var.allowed_network == "private-only" ? false : true
    error_message = "It is not allowed to have conflicting `var.endpoint_type` and `var.allowed_network` values."
  }
}

##############################################################
# Secrets
##############################################################

variable "secrets" {
  type = list(object({
    secret_group_name        = string
    secret_group_description = optional(string)
    existing_secret_group    = optional(bool, false)
    create_access_group      = optional(bool, false)
    access_group_name        = optional(string)
    access_group_roles       = optional(list(string))
    access_group_tags        = optional(list(string))
    secrets = optional(list(object({
      secret_name                                 = string
      secret_description                          = optional(string)
      secret_type                                 = optional(string)
      imported_cert_certificate                   = optional(string)
      imported_cert_private_key                   = optional(string)
      imported_cert_intermediate                  = optional(string)
      secret_username                             = optional(string)
      secret_labels                               = optional(list(string), [])
      secret_payload_password                     = optional(string, "")
      secret_auto_rotation                        = optional(bool, true)
      secret_auto_rotation_unit                   = optional(string, "day")
      secret_auto_rotation_interval               = optional(number, 89)
      service_credentials_ttl                     = optional(string, "7776000") # 90 days
      service_credentials_source_service_crn      = optional(string)
      service_credentials_source_service_role_crn = optional(string)
      service_credentials_parameters              = optional(map(string))
      custom_credentials_configurations           = optional(string)
      custom_credentials_parameters               = optional(bool, false)
      job_parameters = optional(object({
        integer_values = optional(map(number))
        string_values  = optional(map(string))
        boolean_values = optional(map(bool))
      }), {})
    })))
  }))
  description = "Secret Manager secrets configurations."
  default     = []

  validation {
    condition     = !(var.existing_sm_instance_crn == null && var.sm_service_plan == "dedicated") || length(var.secrets) == 0
    error_message = "The `secrets` input is not supported with the `dedicated` plan, because Vault Dedicated does not expose the Secrets Manager API. Use the HashiCorp Vault provider to manage secrets in the instance."
  }
}
##############################################################
# On-premises HSM
##############################################################

variable "enable_hsm" {
  type        = bool
  description = "Set to `true` to connect a Vault Dedicated instance to on-premises Thales Luna HSMs. Requires `hsm_destination`, `hsm_paths`, `hsm_server_ca_certificates`, `hsm_client_certificate` and `hsm_ha_groups`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform)"
  default     = false

  validation {
    condition     = !var.enable_hsm || var.existing_sm_instance_crn != null || var.sm_service_plan == "dedicated"
    error_message = "On-premises HSM is only supported with Vault Dedicated. Set `sm_service_plan` to `dedicated` or pass the CRN of an existing Vault Dedicated instance in `existing_sm_instance_crn`."
  }
}

variable "hsm_destination" {
  type = object({
    name        = string
    vendor      = optional(string, "thales_luna")
    description = optional(string)
  })
  description = "The HSM destination to create. Only the `thales_luna` vendor is supported. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#creating-hsm-destination)"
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

variable "hsm_paths" {
  type = map(object({
    name                                = string
    description                         = optional(string)
    private_path_service_gateway_crn    = string
    private_path_service_gateway_policy = optional(string, "permit")
  }))
  description = "HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the instance region. The gateway policy is `permit` (default) or `review`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#adding-hsm-paths)"
  default     = {}

  validation {
    condition     = !var.enable_hsm || length(var.hsm_paths) >= 1
    error_message = "At least one path must be set in `hsm_paths` when `enable_hsm` is `true`."
  }

  validation {
    condition     = alltrue([for path in var.hsm_paths : contains(["permit", "review"], path.private_path_service_gateway_policy)])
    error_message = "The `private_path_service_gateway_policy` value of each path in `hsm_paths` must be `permit` or `review`."
  }
}

variable "hsm_server_ca_certificates" {
  type        = map(string)
  description = "The PEM server CA certificate of each path, keyed like `hsm_paths`. It is uploaded and activated for the path. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#adding-server-ca)"
  default     = {}

  validation {
    condition     = !var.enable_hsm || toset(keys(var.hsm_server_ca_certificates)) == toset(keys(var.hsm_paths))
    error_message = "The keys of `hsm_server_ca_certificates` must be the same as the keys of `hsm_paths`."
  }
}

variable "hsm_path_poll_timeout_seconds" {
  type        = number
  description = "Maximum time, in seconds, to wait for each path to complete. With the `review` policy, approve the connection within this time, or approve it and run the apply again."
  default     = 900

  validation {
    condition     = var.hsm_path_poll_timeout_seconds > 0
    error_message = "The `hsm_path_poll_timeout_seconds` value must be greater than 0."
  }
}

variable "hsm_path_poll_interval_seconds" {
  type        = number
  description = "The number of seconds between two health checks of a path."
  default     = 20

  validation {
    condition     = var.hsm_path_poll_interval_seconds > 0
    error_message = "The `hsm_path_poll_interval_seconds` value must be greater than 0."
  }
}

variable "hsm_client_certificate" {
  type = object({
    name        = string
    signed_cert = optional(string)
  })
  description = "Client certificate for the HSM. Leave `signed_cert` unset on the first apply, sign the CSR output with the partition CA, then set it and apply again. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#signing-csr-registering-client-hsm)"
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
  description = "HA groups of HSM partitions, keyed by a short name. `group_label` and `group_serial` cannot be changed later. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#creating-hsm-ha-groups)"
  default     = {}
}
