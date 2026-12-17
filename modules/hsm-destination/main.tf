##############################################################################
# HSM destination for Secrets Manager Vault Dedicated
##############################################################################

locals {
  sign_in_terraform    = var.client_certificate.signing_ca != null
  activate_client_cert = local.sign_in_terraform || var.client_certificate.signed_cert != null
  signed_cert          = local.sign_in_terraform ? tls_locally_signed_cert.client_certificate[0].cert_pem : var.client_certificate.signed_cert
}

resource "ibm_sm_hsm_destination" "destination" {
  instance_id = var.existing_sm_instance_guid
  region      = var.existing_sm_instance_region
  name        = var.destination_name
  description = var.destination_description
  vendor      = var.vendor
}

resource "ibm_sm_hsm_ha_group" "ha_group" {
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  name           = var.ha_group.name
  description    = var.ha_group.description
  group_label    = var.ha_group.group_label
  group_serial   = var.ha_group.group_serial
  member_serials = var.ha_group.member_serials
}

resource "ibm_sm_hsm_path" "path" {
  for_each       = var.paths
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  name           = each.key
  description    = each.value.description
  crn            = each.value.crn
}

resource "ibm_sm_hsm_server_ca" "server_ca" {
  for_each       = var.paths
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id
  name           = each.value.server_ca.name
  description    = each.value.server_ca.description
  certificate    = each.value.server_ca.certificate
  status         = "active"
}

resource "ibm_sm_hsm_path_build" "path_build" {
  for_each       = var.paths
  depends_on     = [ibm_sm_hsm_server_ca.server_ca]
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id
}

resource "ibm_sm_hsm_path_health_check" "path_health_check" {
  for_each       = var.run_path_health_check ? var.paths : {}
  depends_on     = [ibm_sm_hsm_path_build.path_build]
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  path_id        = ibm_sm_hsm_path.path[each.key].path_id
}

resource "ibm_sm_hsm_client_certificate" "client_certificate" {
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  name           = var.client_certificate.name
  description    = var.client_certificate.description
}

# Sign the platform-generated CSR with the CA trusted by the HSM, so the certificate is activated in the same apply
resource "tls_locally_signed_cert" "client_certificate" {
  count                 = local.sign_in_terraform ? 1 : 0
  cert_request_pem      = ibm_sm_hsm_client_certificate.client_certificate.csr
  ca_cert_pem           = var.client_certificate.signing_ca.cert_pem
  ca_private_key_pem    = var.signing_ca_private_key
  validity_period_hours = var.client_certificate.signing_ca.validity_period_hours
  allowed_uses          = ["digital_signature", "key_encipherment", "client_auth"]
}

resource "ibm_sm_hsm_client_certificate_activation" "client_certificate_activation" {
  count          = local.activate_client_cert ? 1 : 0
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
  cert_id        = ibm_sm_hsm_client_certificate.client_certificate.cert_id
  signed_cert    = local.signed_cert
}

resource "ibm_sm_hsm_destination_apply" "destination_apply" {
  count = var.apply_destination && local.activate_client_cert ? 1 : 0
  depends_on = [
    ibm_sm_hsm_ha_group.ha_group,
    ibm_sm_hsm_path_build.path_build,
    ibm_sm_hsm_client_certificate_activation.client_certificate_activation
  ]
  instance_id    = var.existing_sm_instance_guid
  region         = var.existing_sm_instance_region
  destination_id = ibm_sm_hsm_destination.destination.destination_id
}
