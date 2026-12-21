##############################################################################
# On-premises Thales Luna HSM destination for an existing Vault Dedicated instance
#
# This example assumes that the Vault Dedicated instance, the Private Path service gateways in front of the HSM appliances
# (and the Direct Link / load balancer networking behind them) already exist. It does not create them.
##############################################################################

locals {
  paths = {
    for key, gateway_crn in var.private_path_service_gateway_crns : key => {
      name                             = "hsm-${key}"
      description                      = "HSM appliance ${key}"
      private_path_service_gateway_crn = gateway_crn
      server_ca_certificate            = file(var.server_ca_certificate_paths[key])
    }
  }
}

module "secrets_manager" {
  source                   = "../.."
  resource_group_id        = null # not used when passing `existing_sm_instance_crn`
  secrets_manager_name     = "existing"
  existing_sm_instance_crn = var.existing_sm_instance_crn

  enable_hsm = true
  hsm_config = {
    destination_name                    = var.destination_name
    destination_description             = "On-premises Thales Luna HSM"
    private_path_service_gateway_policy = var.private_path_service_gateway_policy

    paths = local.paths

    client_certificate = {
      name        = var.client_certificate_name
      signed_cert = var.signed_client_certificate
    }

    ha_groups = var.hsm_ha_groups
  }
}
