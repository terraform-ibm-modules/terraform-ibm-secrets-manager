##############################################################################
# Outputs
##############################################################################

output "destination_id" {
  description = "ID of the HSM destination."
  value       = ibm_sm_hsm_destination.destination.destination_id
}

output "ha_group_id" {
  description = "ID of the HA group."
  value       = ibm_sm_hsm_ha_group.ha_group.ha_group_id
}

output "path_ids" {
  description = "Map of path name to path ID."
  value       = { for k, v in ibm_sm_hsm_path.path : k => v.path_id }
}

output "server_ca_ids" {
  description = "Map of path name to Server CA ID."
  value       = { for k, v in ibm_sm_hsm_server_ca.server_ca : k => v.server_ca_id }
}

output "client_certificate_id" {
  description = "ID of the client certificate."
  value       = ibm_sm_hsm_client_certificate.client_certificate.cert_id
}

output "client_certificate_csr" {
  description = "PEM CSR of the client certificate. Only needed when the certificate is signed outside of Terraform (`client_certificate.signed_cert`)."
  value       = ibm_sm_hsm_client_certificate.client_certificate.csr
}

output "destination_applied" {
  description = "Whether the destination configuration was applied to the Vault instance."
  value       = length(ibm_sm_hsm_destination_apply.destination_apply) > 0
}
