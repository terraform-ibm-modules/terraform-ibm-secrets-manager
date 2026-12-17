##############################################################################
# Outputs
##############################################################################

output "secrets_manager_guid" {
  value       = local.secrets_manager_guid
  description = "GUID of Secrets Manager instance"
}

output "secrets_manager_id" {
  value       = var.existing_sm_instance_crn != null ? var.existing_sm_instance_crn : ibm_resource_instance.secrets_manager_instance[0].crn
  description = "ID of the Secrets Manager instance"
}


output "secrets_manager_name" {
  value       = var.existing_sm_instance_crn != null ? data.ibm_resource_instance.sm_instance[0].name : ibm_resource_instance.secrets_manager_instance[0].name
  description = "Name of the Secrets Manager instance"
}

output "secrets_manager_crn" {
  value       = var.existing_sm_instance_crn != null ? var.existing_sm_instance_crn : ibm_resource_instance.secrets_manager_instance[0].crn
  description = "CRN of the Secrets Manager instance"
}

output "secrets_manager_region" {
  value       = var.existing_sm_instance_crn != null ? local.existing_sm_region : var.region
  description = "Region of the Secrets Manager instance"
}

output "secret_groups" {
  value       = one(module.secrets[*].secret_groups)
  description = "IDs of the secret groups. `null` for the `dedicated` plan."
}

output "secrets" {
  value       = one(module.secrets[*].secrets)
  description = "List of Secrets Manager secret configuration data. `null` for the `dedicated` plan."
}

output "hsm_destination_id" {
  value       = one(module.hsm_destination[*].destination_id)
  description = "ID of the HSM destination. `null` if `hsm_destination` is not set."
}

output "hsm_client_certificate_csr" {
  value       = one(module.hsm_destination[*].client_certificate_csr)
  description = "CSR of the HSM client certificate. Sign it with your HSM CA and pass it in `hsm_destination.client_certificate.signed_cert`. `null` if `hsm_destination` is not set."
}

output "hsm_destination_applied" {
  value       = one(module.hsm_destination[*].destination_applied)
  description = "Whether the HSM destination was applied to the Vault instance. `null` if `hsm_destination` is not set."
}
##############################################################################
