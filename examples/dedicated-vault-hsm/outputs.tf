output "secrets_manager_guid" {
  value       = module.secrets_manager.secrets_manager_guid
  description = "GUID of Secrets Manager instance."
}

output "hsm_destination_id" {
  value       = module.secrets_manager.hsm_destination_id
  description = "ID of the HSM destination."
}

output "hsm_destination_applied" {
  value       = module.secrets_manager.hsm_destination_applied
  description = "Whether the HSM destination was applied to the Vault instance."
}
