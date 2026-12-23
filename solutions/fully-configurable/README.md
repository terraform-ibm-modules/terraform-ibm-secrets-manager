# Cloud automation for Secrets Manager (Fully configurable)

:exclamation: **Important:** This solution is not intended to be called by other modules because it contains a provider configuration and is not compatible with the `for_each`, `count`, and `depends_on` arguments. For more information, see [Providers Within Modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers).

## On-premises HSM (Vault Dedicated)

Setting `enable_hsm = true` and passing `hsm_destination`, `hsm_paths`, `hsm_server_ca_certificates` and `hsm_client_certificate` connects a Vault Dedicated instance to on-premises Thales Luna HSMs. It works with a new instance when `service_plan` is `dedicated`, or with an existing Vault Dedicated instance that is passed by CRN in `existing_secrets_manager_crn`. See the [on-prem-hsm example](../../examples/on-prem-hsm) and the [IBM Cloud documentation](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform).

Assumes the Private Path service gateways in front of the HSM appliances already exist. Direct Link, load balancers and the customer-side networking are not created.

Deployment takes two applies:

1. The first apply creates the destination, Private Path account policies, paths, server CAs, path builds, path health checks and the client certificate. Sign the CSR from the `hsm_client_certificate_csr` output with the HSM partition CA and register the client on the appliances.
2. Set `hsm_client_certificate.signed_cert` and `hsm_ha_groups` and apply again to activate the certificate and apply the destination. Check that the `hsm_destination_health` output is `healthy`.

If `hsm_private_path_service_gateway_policy` is `review`, the Private Path connections must be approved before the paths complete.
