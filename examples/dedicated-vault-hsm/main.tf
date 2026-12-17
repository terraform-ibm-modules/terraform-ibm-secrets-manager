module "resource_group" {
  source  = "terraform-ibm-modules/resource-group/ibm"
  version = "1.6.1"
  # if an existing resource group is not set (null) create a new one using prefix
  resource_group_name          = var.resource_group == null ? "${var.prefix}-resource-group" : null
  existing_resource_group_name = var.resource_group
}

##############################################################################
# Vault Dedicated instance connected to an on-premises HSM
#
# The HSM must be reachable through a private path gateway (`hsm_path_crn`).
# Apply once to get the client certificate CSR (`hsm_client_certificate_csr` output),
# sign it with your HSM CA, set `hsm_client_signed_cert` and apply again.
##############################################################################

module "secrets_manager" {
  source               = "../.."
  resource_group_id    = module.resource_group.resource_group_id
  region               = var.region
  secrets_manager_name = "${var.prefix}-secrets-manager" #tfsec:ignore:general-secrets-no-plaintext-exposure
  sm_service_plan      = "dedicated"
  allowed_network      = "public-and-private"
  resource_tags        = var.resource_tags

  hsm_destination = {
    destination_name = "${var.prefix}-hsm-destination"
    ha_group = {
      name           = "${var.prefix}-ha-group"
      group_label    = var.hsm_group_label
      group_serial   = var.hsm_group_serial
      member_serials = var.hsm_member_serials
    }
    paths = {
      "${var.prefix}-hsm-path-1" = {
        crn = var.hsm_path_crn
        server_ca = {
          name        = "${var.prefix}-hsm-server-ca-1"
          certificate = var.hsm_server_ca_certificate
        }
      }
    }
    client_certificate = {
      name        = "${var.prefix}-hsm-client-cert"
      signed_cert = var.hsm_client_signed_cert
    }
  }
}
