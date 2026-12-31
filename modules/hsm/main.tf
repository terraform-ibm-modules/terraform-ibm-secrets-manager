##############################################################################
# On-premises HSM integration for Vault Dedicated
#
# Connects a Secrets Manager Vault Dedicated instance to on-premises Thales Luna HSMs
# through Private Path service gateways.
# Docs: https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform
#
# Deployment needs two applies, because the client certificate is signed outside of Terraform.
#
#  First apply (`client_certificate.signed_cert` not set)
#    - Creates the HSM destination
#    - For each path: account policy, path, server CA (activated), path build and health check
#    - Creates the client certificate, which generates the CSR (`client_certificate_csr` output)
#    - Creates the HA groups, if `ha_groups` is set
#
#  Manual step
#    - Sign the CSR with the HSM partition CA and register the client on the HSM appliances
#
#  Second apply (`client_certificate.signed_cert` set, and at least one entry in `ha_groups`)
#    - Uploads and activates the signed certificate
#    - Creates any HA groups that do not exist yet
#    - Applies the destination configuration and reads the destination health
##############################################################################

##############################################################################
# Locals
##############################################################################

locals {
  # Secrets Manager CRN format: crn:v1:bluemix:public:secrets-manager:<region>:a/<account>:<guid>::
  parsed_sm_crn = split(":", var.existing_sm_instance_crn)
  sm_guid       = local.parsed_sm_crn[7]
  sm_region     = local.parsed_sm_crn[5]

  signed_cert_provided = var.client_certificate.signed_cert != null

  # A destination without an active client certificate or an HA group ends with `not_configured` health, which fails the apply
  apply_destination = local.signed_cert_provided && length(var.ha_groups) > 0
}

##############################################################################
# HSM destination
##############################################################################

# Read to verify that the instance uses the Vault Dedicated plan
data "ibm_resource_instance" "sm_instance" {
  identifier = var.existing_sm_instance_crn
}

# Generates the account ID that the Private Path account policies grant access to
resource "ibm_sm_hsm_destination" "destination" {
  instance_id = local.sm_guid
  region      = local.sm_region
  name        = var.destination.name
  description = var.destination.description
  vendor      = var.destination.vendor

  lifecycle {
    precondition {
      condition     = data.ibm_resource_instance.sm_instance.plan == "dedicated"
      error_message = "On-premises HSM is only supported with Vault Dedicated, but the Secrets Manager instance `${var.existing_sm_instance_crn}` uses the `${data.ibm_resource_instance.sm_instance.plan}` plan. Use an instance that was provisioned with the `dedicated` plan."
    }
  }
}

##############################################################################
# HSM paths (one per HSM appliance)
##############################################################################

# Allows the destination account to connect to the Private Path service gateway of each path.
# The gateway ID is the last element of the gateway CRN.
resource "ibm_is_private_path_service_gateway_account_policy" "private_path_account_policy" {
  for_each = var.paths

  private_path_service_gateway = regex("[^:]+$", each.value.private_path_service_gateway_crn)
  account                      = ibm_sm_hsm_destination.destination.account_id
  access_policy                = each.value.private_path_service_gateway_policy
}

# Network route to one HSM appliance, through its Private Path service gateway
resource "ibm_sm_hsm_path" "path" {
  for_each = var.paths

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  name           = each.value.name
  description    = each.value.description
  crn            = each.value.private_path_service_gateway_crn
}

# Server CA used to verify the identity of the HSM appliance.
# It must be `active` before the path can be built.
resource "ibm_sm_hsm_server_ca" "server_ca" {
  for_each = var.paths

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id
  name           = "${each.value.name}-server-ca"
  certificate    = sensitive(var.server_ca_certificates[each.key])
  status         = "active"
}

# Requests the connection to the HSM appliance. The build is asynchronous.
resource "ibm_sm_hsm_path_build" "path_build" {
  for_each = var.paths

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id

  depends_on = [
    ibm_sm_hsm_server_ca.server_ca,
    ibm_is_private_path_service_gateway_account_policy.private_path_account_policy
  ]
}

##############################################################################
# Path health check
##############################################################################

# IAM token for the API calls made by the health check script
data "ibm_iam_auth_token" "token" {}

# Path state before the check, used to decide whether the check must run again.
# When a path is added, Terraform defers this read for every path (it tracks pending changes per resource,
# not per instance), so the check of the existing paths runs again. It exits right away for a `completed` path.
data "ibm_sm_hsm_path" "path_state_before_check" {
  for_each = var.paths

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id

  depends_on = [ibm_sm_hsm_path_build.path_build]
}

# Runs scripts/path_health_check.sh (needs bash and curl), which calls the health check API until
# the path is `completed`, cannot complete, or times out.
# With the `review` policy, approve the connection on the Private Path service gateway while it runs.
# A failed check does not stop the apply. The check runs on every apply until the path is `completed`.
resource "terraform_data" "path_health_check" {
  for_each = var.paths

  triggers_replace = [
    ibm_sm_hsm_path_build.path_build[each.key].id,
    # timestamp() forces the check to run again while the path is not `completed`
    data.ibm_sm_hsm_path.path_state_before_check[each.key].provisioning_state == "completed" ? "completed" : timestamp()
  ]

  provisioner "local-exec" {
    interpreter = ["/bin/bash"]
    command     = "${path.module}/scripts/path_health_check.sh"
    on_failure  = continue
    environment = {
      IAM_TOKEN      = data.ibm_iam_auth_token.token.iam_access_token
      REGION         = local.sm_region
      INSTANCE_ID    = local.sm_guid
      DESTINATION_ID = ibm_sm_hsm_destination.destination.destination_id
      PATH_ID        = ibm_sm_hsm_path.path[each.key].path_id
      PATH_NAME      = each.value.name
      GATEWAY_CRN    = each.value.private_path_service_gateway_crn
      TIMEOUT        = tostring(var.path_poll_timeout_seconds)
      INTERVAL       = tostring(var.path_poll_interval_seconds)
      ENDPOINT_TYPE  = var.endpoint_type
    }
  }
}

# Path state after the check, used by the `path_health` output and the destination apply precondition
data "ibm_sm_hsm_path" "path_status" {
  for_each = var.paths

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id

  depends_on = [terraform_data.path_health_check]
}

##############################################################################
# Client certificate
##############################################################################

# Generates the CSR, which is signed outside of Terraform with the HSM partition CA
resource "ibm_sm_hsm_client_certificate" "client_certificate" {
  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  name           = var.client_certificate.name
}

# Second apply: uploads and activates the signed certificate.
# Destroying this resource only removes it from the state.
resource "ibm_sm_hsm_client_certificate_activation" "client_certificate_activation" {
  count = local.signed_cert_provided ? 1 : 0

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  cert_id        = ibm_sm_hsm_client_certificate.client_certificate.cert_id
  signed_cert    = sensitive(var.client_certificate.signed_cert)

  lifecycle {
    postcondition {
      condition     = self.provisioning_state == "active"
      error_message = "The HSM client certificate is in the `${self.provisioning_state}` state, but `active` is expected after the signed certificate is uploaded. Only one client certificate can be active per destination."
    }
  }
}

##############################################################################
# HA groups
##############################################################################

# Combines HSM partitions into one highly available unit.
# Does not depend on the client certificate, so it can be created in either apply.
resource "ibm_sm_hsm_ha_group" "ha_group" {
  for_each = var.ha_groups

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  name           = each.value.name
  group_label    = each.value.group_label
  group_serial   = each.value.group_serial
  member_serials = each.value.member_serials
}

##############################################################################
# Destination apply and health
##############################################################################

# destination_apply does not detect changes to these inputs on its own, so this hash forces it to run again.
resource "terraform_data" "destination_apply_trigger" {
  input = sha256(jsonencode([
    var.paths,
    var.server_ca_certificates,
    var.ha_groups,
    var.client_certificate
  ]))
}

# Second apply: applies the destination configuration to the Vault Dedicated cluster.
# Fails with `secrets-manager.20187E` unless at least one path is `completed`.
resource "ibm_sm_hsm_destination_apply" "destination_apply" {
  count = local.apply_destination ? 1 : 0

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id

  lifecycle {
    replace_triggered_by = [terraform_data.destination_apply_trigger]

    precondition {
      condition     = anytrue([for path in data.ibm_sm_hsm_path.path_status : path.provisioning_state == "completed"])
      error_message = "At least one HSM path must be in the `completed` provisioning state before applying the destination configuration. If account policy is `review`, approve the pending connection on each Private Path service gateway and ensure the path build has finished."
    }
  }

  depends_on = [
    terraform_data.path_health_check,
    ibm_sm_hsm_client_certificate_activation.client_certificate_activation,
    ibm_sm_hsm_ha_group.ha_group
  ]
}

# Health of the destination and its client certificate, HA groups, paths and server CAs
data "ibm_sm_hsm_destination_health" "destination_health" {
  count = local.apply_destination ? 1 : 0

  instance_id    = local.sm_guid
  region         = local.sm_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id

  depends_on = [ibm_sm_hsm_destination_apply.destination_apply]
}
