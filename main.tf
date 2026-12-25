##############################################################################
# Secrets Manager Module
##############################################################################

# Validation
locals {
  # Validation (approach based on https://github.com/hashicorp/terraform/issues/25609#issuecomment-1057614400)
  # tflint-ignore: terraform_unused_declarations
  validate_is_hpcs_key = var.existing_sm_instance_crn == null ? var.is_hpcs_key && local.kms_service_name != "hs-crypto" ? tobool("When is_hpcs_key is set to true then the key provided through kms_key_crn must be a Hyper Protect Crypto Services key") : true : true
}

locals {
  # The `dedicated` plan is a Vault Enterprise cluster. It does not expose the Secrets Manager API (`/api/v2/...`) and has no
  # IAM credentials engine, so everything that depends on them is skipped. The cluster is configured with the HashiCorp Vault provider.
  # For an existing instance, the plan is read from the instance.
  is_dedicated_plan = var.existing_sm_instance_crn == null ? var.sm_service_plan == "dedicated" : data.ibm_resource_instance.sm_instance[0].plan == "dedicated"

  parsed_existing_sm_instance_crn = var.existing_sm_instance_crn != null ? split(":", var.existing_sm_instance_crn) : []
  existing_sm_guid                = length(local.parsed_existing_sm_instance_crn) > 0 ? local.parsed_existing_sm_instance_crn[7] : null
  existing_sm_region              = length(local.parsed_existing_sm_instance_crn) > 0 ? local.parsed_existing_sm_instance_crn[5] : null
}


data "ibm_resource_instance" "sm_instance" {
  count      = var.existing_sm_instance_crn == null ? 0 : 1
  identifier = var.existing_sm_instance_crn
}

# Create Secrets Manager Instance
resource "ibm_resource_instance" "secrets_manager_instance" {
  count             = var.existing_sm_instance_crn == null ? 1 : 0
  depends_on        = [time_sleep.wait_for_authorization_policy]
  name              = var.secrets_manager_name
  service           = "secrets-manager"
  plan              = var.sm_service_plan
  location          = var.region
  resource_group_id = var.resource_group_id
  tags              = var.resource_tags
  parameters = {
    "allowed_network" = var.allowed_network
    "kms_instance"    = local.kms_instance_guid
    "kms_key"         = var.kms_key_crn
  }

  timeouts {
    create = "30m" # Extending provisioning time to 30 minutes
  }
}

# Create IAM credentials engine using s2s auth
resource "ibm_iam_authorization_policy" "iam_identity_policy" {
  count                       = var.skip_iam_authorization_policy || local.is_dedicated_plan ? 0 : 1
  source_service_name         = "secrets-manager"
  source_resource_instance_id = local.secrets_manager_guid
  target_service_name         = "iam-identity"
  roles                       = ["Operator", "User API key creator", "Service ID creator"]
  description                 = "Allows Secrets Manager instance ${local.secrets_manager_guid} access to the IAM Identity service to enable creating IAM credentials."
}

resource "ibm_iam_authorization_policy" "iam_groups_policy" {
  count                       = var.skip_iam_authorization_policy || local.is_dedicated_plan ? 0 : 1
  source_service_name         = "secrets-manager"
  source_resource_instance_id = local.secrets_manager_guid
  target_service_name         = "iam-groups"
  roles                       = ["Groups Service Member Manage"]
  description                 = "Allows Secrets Manager instance ${local.secrets_manager_guid} `Groups Service Member Manage` access to the IAM Groups service to enable creating IAM credentials."
}

##############################################################################
# Attach Access Tags
##############################################################################

data "ibm_iam_access_tag" "access_tags" {
  for_each = length(var.access_tags) != 0 ? toset(var.access_tags) : []
  name     = each.value
}

resource "ibm_resource_tag" "secrets_manager_tag" {
  depends_on  = [data.ibm_iam_access_tag.access_tags] # Force dependency on data source validation to ensure access_tags exist and are valid before use.
  count       = var.existing_sm_instance_crn == null && length(var.access_tags) > 0 ? 1 : 0
  resource_id = ibm_resource_instance.secrets_manager_instance[0].crn
  tags        = var.access_tags
  tag_type    = "access"
}

#######################################################################################################################
# KMS Key
#######################################################################################################################
locals {
  create_kms_auth_policy  = var.kms_encryption_enabled && !var.skip_kms_iam_authorization_policy && var.existing_sm_instance_crn == null
  create_hpcs_auth_policy = local.create_kms_auth_policy == true && var.is_hpcs_key ? 1 : 0

  kms_service_name  = var.kms_encryption_enabled && var.kms_key_crn != null ? module.kms_key_crn_parser[0].service_name : null
  kms_account_id    = var.kms_encryption_enabled && var.kms_key_crn != null ? module.kms_key_crn_parser[0].account_id : null
  kms_key_id        = var.kms_encryption_enabled && var.kms_key_crn != null ? module.kms_key_crn_parser[0].resource : null
  kms_instance_guid = var.kms_encryption_enabled && var.kms_key_crn != null ? module.kms_key_crn_parser[0].service_instance : null
}

########################################################################################################################
# Parse KMS info from CRN
########################################################################################################################

module "kms_key_crn_parser" {
  count   = var.kms_encryption_enabled ? 1 : 0
  source  = "terraform-ibm-modules/common-utilities/ibm//modules/crn-parser"
  version = "1.9.0"
  crn     = var.kms_key_crn != null ? var.kms_key_crn : ""
}

# Create auth policy (scoped to exact KMS key)
resource "ibm_iam_authorization_policy" "kms_policy" {
  count                    = local.create_kms_auth_policy ? 1 : 0
  source_service_name      = "secrets-manager"
  source_resource_group_id = var.resource_group_id
  roles                    = ["Reader"]
  description              = "Allow all Secrets Manager instances in the resource group ${var.resource_group_id} to read the ${local.kms_service_name} key ${local.kms_key_id} from the instance GUID ${local.kms_instance_guid}."
  resource_attributes {
    name     = "serviceName"
    operator = "stringEquals"
    value    = local.kms_service_name
  }
  resource_attributes {
    name     = "accountId"
    operator = "stringEquals"
    value    = local.kms_account_id
  }
  resource_attributes {
    name     = "serviceInstance"
    operator = "stringEquals"
    value    = local.kms_instance_guid
  }
  resource_attributes {
    name     = "resourceType"
    operator = "stringEquals"
    value    = "key"
  }
  resource_attributes {
    name     = "resource"
    operator = "stringEquals"
    value    = local.kms_key_id
  }
  # Scope of policy now includes the key, so ensure to create new policy before
  # destroying old one to prevent any disruption to every day services.
  lifecycle {
    create_before_destroy = true
  }

}

# workaround for https://github.com/IBM-Cloud/terraform-provider-ibm/issues/4478
resource "time_sleep" "wait_for_authorization_policy" {
  count      = var.existing_sm_instance_crn == null ? 1 : 0
  depends_on = [ibm_iam_authorization_policy.kms_policy, ibm_iam_authorization_policy.en_policy]

  create_duration = "30s"
}

# if using HPCS ,create a second IAM authorization that assigns the Viewer platform access in Hyper Protect Crypto Services .[Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-mng-data#using-byok)
resource "ibm_iam_authorization_policy" "secrets_manager_hpcs_policy" {
  count                       = local.create_hpcs_auth_policy
  source_service_name         = "secrets-manager"
  source_resource_group_id    = var.resource_group_id
  target_service_name         = local.kms_service_name
  target_resource_instance_id = local.kms_instance_guid
  roles                       = ["Viewer"]
  description                 = "Allow all Secrets Manager instances in the resource group ${var.resource_group_id} viewer access to the ${local.kms_service_name} instance GUID ${local.kms_instance_guid}."
}

# workaround for https://github.com/IBM-Cloud/terraform-provider-ibm/issues/4478
resource "time_sleep" "wait_for_sm_hpcs_authorization_policy" {
  count      = local.create_hpcs_auth_policy
  depends_on = [ibm_iam_authorization_policy.secrets_manager_hpcs_policy]

  create_duration = "30s"
}

locals {
  secrets_manager_guid   = var.existing_sm_instance_crn != null ? local.existing_sm_guid : tolist(ibm_resource_instance.secrets_manager_instance[*].guid)[0]
  secrets_manager_region = var.existing_sm_instance_crn != null ? local.existing_sm_region : var.region
}

##############################################################################
# Context Based Restrictions
##############################################################################
module "cbr_rule" {
  count            = length(var.cbr_rules) > 0 ? length(var.cbr_rules) : 0
  source           = "terraform-ibm-modules/cbr/ibm//modules/cbr-rule-module"
  version          = "1.37.8"
  rule_description = var.cbr_rules[count.index].description
  enforcement_mode = var.cbr_rules[count.index].enforcement_mode
  rule_contexts    = var.cbr_rules[count.index].rule_contexts
  resources = [{
    attributes = [
      {
        name     = "accountId"
        value    = var.cbr_rules[count.index].account_id
        operator = "stringEquals"
      },
      {
        name     = "serviceInstance"
        value    = local.secrets_manager_guid
        operator = "stringEquals"
      },
      {
        name     = "serviceName"
        value    = "secrets-manager"
        operator = "stringEquals"
      }
    ]
  }]
  operations = [{
    api_types = [{
      api_type_id = "crn:v1:bluemix:public:context-based-restrictions::::api-type:"
    }]
  }]
}

##############################################################################
# Event Notification
##############################################################################

# Create IAM Authorization Policies to allow SM to access event notification
resource "ibm_iam_authorization_policy" "en_policy" {
  # if existing SM instance CRN is passed (!= null), then never create a policy
  count                       = var.existing_sm_instance_crn != null || (var.enable_event_notification == false || var.skip_en_iam_authorization_policy) ? 0 : 1
  source_service_name         = "secrets-manager"
  source_resource_group_id    = var.resource_group_id
  target_service_name         = "event-notifications"
  target_resource_instance_id = regex(".*:(.*)::", var.existing_en_instance_crn)[0]
  roles                       = ["Event Source Manager"]
  description                 = "Allow all Secrets Manager instances in the resource group ${var.resource_group_id} 'Event Source Manager' role access on the Event Notification instance GUID ${regex(".*:(.*)::", var.existing_en_instance_crn)[0]}"
}

resource "ibm_sm_en_registration" "sm_en_registration" {
  # if existing SM instance CRN is passed (!= null), then never register EN
  count                                  = var.existing_sm_instance_crn == null && var.enable_event_notification ? 1 : 0
  depends_on                             = [time_sleep.wait_for_authorization_policy]
  instance_id                            = local.secrets_manager_guid
  region                                 = local.secrets_manager_region
  event_notifications_instance_crn       = var.existing_en_instance_crn
  event_notifications_source_description = "Secret Manager"
  event_notifications_source_name        = var.secrets_manager_name
  endpoint_type                          = var.endpoint_type
}

##############################################################################
# Secret Groups/Secrets
##############################################################################

module "secrets" {
  count                       = local.is_dedicated_plan ? 0 : 1
  source                      = "./modules/secrets"
  existing_sm_instance_guid   = local.secrets_manager_guid
  existing_sm_instance_region = local.secrets_manager_region
  secrets                     = var.secrets
  endpoint_type               = var.endpoint_type
}

##############################################################################
# On-premises HSM (Vault Dedicated)
##############################################################################

module "hsm" {
  count                               = var.enable_hsm ? 1 : 0
  source                              = "./modules/hsm"
  existing_sm_instance_crn            = var.existing_sm_instance_crn != null ? var.existing_sm_instance_crn : ibm_resource_instance.secrets_manager_instance[0].crn
  destination                         = var.hsm_destination
  private_path_service_gateway_policy = var.hsm_private_path_service_gateway_policy
  paths                               = var.hsm_paths
  server_ca_certificates              = var.hsm_server_ca_certificates
  path_build_wait_duration            = var.hsm_path_build_wait_duration
  client_certificate                  = var.hsm_client_certificate
  ha_groups                           = var.hsm_ha_groups
}

##############################################################################
# Check Blocks
##############################################################################

check "warn_hpcs_deprecation" {
  assert {
    condition = !(
      (var.kms_key_crn != null && can(regex(".*hs-crypto.*", var.kms_key_crn)))
    )
    error_message = "WARNING (Non-fatal, execution will continue): An IBM Cloud Hyper Protect Crypto Services (hs-crypto) instance or key CRN was provided. Note that IBM Cloud Hyper Protect Crypto Services is deprecated. Consider migrating to a supported alternative."
  }
}
