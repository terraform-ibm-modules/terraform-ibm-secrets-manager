##############################################################################
# On-premises Thales Luna HSM destination for an existing Vault Dedicated instance
#
# This example assumes that the Vault Dedicated instance, the Private Path service gateways in front of the HSM appliances
# (and the Direct Link / load balancer networking behind them) already exist. It does not create them.
##############################################################################

module "secrets_manager" {
  source                   = "../.."
  resource_group_id        = null # not used when passing `existing_sm_instance_crn`
  secrets_manager_name     = "existing"
  existing_sm_instance_crn = var.existing_sm_instance_crn

  enable_hsm                              = true
  hsm_destination                         = var.hsm_destination
  hsm_private_path_service_gateway_policy = var.hsm_private_path_service_gateway_policy
  hsm_paths                               = var.hsm_paths
  hsm_server_ca_certificates              = var.hsm_server_ca_certificates
  hsm_path_build_wait_duration            = var.hsm_path_build_wait_duration
  hsm_client_certificate                  = var.hsm_client_certificate
  hsm_ha_groups                           = var.hsm_ha_groups
}
