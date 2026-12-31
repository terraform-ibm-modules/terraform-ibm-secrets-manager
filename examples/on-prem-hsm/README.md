# On-premises HSM example

<!-- BEGIN SCHEMATICS DEPLOY HOOK -->
<p>
  <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-on-prem-hsm-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/on-prem-hsm">
    <img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics">
  </a><br>
  ℹ️ Ctrl/Cmd+Click or right-click on the Schematics deploy button to open in a new tab.
</p>
<!-- END SCHEMATICS DEPLOY HOOK -->

An example that connects an existing Vault Dedicated instance of Secrets Manager to on-premises Thales Luna HSMs, with one path for each HSM appliance. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform).

The following resources are provisioned by this example through the [`hsm` submodule](../../modules/hsm):

- An HSM destination (`thales_luna`) in the existing instance.
- A Private Path service gateway account policy, an HSM path, an active server CA, a path build and a path health check for each HSM appliance.
- An HSM client certificate, which generates a CSR (`hsm_client_certificate_csr` output).
- An HSM HA group for each entry in `hsm_ha_groups`.
- In the second apply: the activation of the signed client certificate, and the apply of the destination configuration to the Vault Dedicated cluster.

## Deployment

See the [prerequisites and deployment workflow](../../README.md#on-premises-hsm-vault-dedicated) and the [`hsm` submodule](../../modules/hsm/README.md) for the details. Set the values in `terraform.tfvars` and pass the API key with an environment variable, not a file.

1. **First apply**: leave `hsm_client_certificate.signed_cert` unset.

   ```sh
   export TF_VAR_ibmcloud_api_key=<your-api-key> # pragma: allowlist secret
   terraform init
   terraform apply
   ```

2. If a path policy is `review`, approve the connection on its Private Path service gateway while the apply runs.
3. Sign the CSR (`terraform output -raw hsm_client_certificate_csr`) with the HSM partition CA, and register the client on each HSM appliance with the `secrets_manager_guid` output as the hostname.
4. **Second apply**: set `hsm_client_certificate.signed_cert` in `terraform.tfvars` (`file()` is not available in a tfvars file, so paste the PEM content) and run `terraform apply` again.
5. Check `terraform output hsm_path_health` and `terraform output hsm_destination_health`. The destination `health_state` should be `healthy`.

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
### Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= v1.9.0 |
| <a name="requirement_ibm"></a> [ibm](#requirement\_ibm) | >= 2.12.0 |

### Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_secrets_manager"></a> [secrets\_manager](#module\_secrets\_manager) | ../.. | n/a |

### Resources

No resources.

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_endpoint_type"></a> [endpoint\_type](#input\_endpoint\_type) | The type of endpoint (public or private) to connect to the Secrets Manager API. The Terraform provider uses this endpoint type to interact with the Secrets Manager API. | `string` | `"public"` | no |
| <a name="input_existing_sm_instance_crn"></a> [existing\_sm\_instance\_crn](#input\_existing\_sm\_instance\_crn) | The CRN of an existing Vault Dedicated Secrets Manager instance. | `string` | n/a | yes |
| <a name="input_hsm_client_certificate"></a> [hsm\_client\_certificate](#input\_hsm\_client\_certificate) | Client certificate for the HSM. Leave `signed_cert` unset on the first apply, sign the CSR output with the partition CA, then set it and apply again. | <pre>object({<br/>    name        = string<br/>    signed_cert = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_hsm_destination"></a> [hsm\_destination](#input\_hsm\_destination) | The HSM destination to create. `vendor` must be `thales_luna`. Quota: 1 destination per vendor per instance. | <pre>object({<br/>    name        = string<br/>    vendor      = optional(string, "thales_luna")<br/>    description = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_hsm_ha_groups"></a> [hsm\_ha\_groups](#input\_hsm\_ha\_groups) | HA groups of HSM partitions, keyed by a short name. `group_label` and `group_serial` cannot be changed later. | <pre>map(object({<br/>    name           = string<br/>    group_label    = string<br/>    group_serial   = string<br/>    member_serials = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_hsm_path_poll_interval_seconds"></a> [hsm\_path\_poll\_interval\_seconds](#input\_hsm\_path\_poll\_interval\_seconds) | The number of seconds between two health checks of a path. | `number` | `20` | no |
| <a name="input_hsm_path_poll_timeout_seconds"></a> [hsm\_path\_poll\_timeout\_seconds](#input\_hsm\_path\_poll\_timeout\_seconds) | Maximum time, in seconds, to wait for each path to complete. With the `review` policy, approve the connection within this time, or approve it and run the apply again. | `number` | `900` | no |
| <a name="input_hsm_paths"></a> [hsm\_paths](#input\_hsm\_paths) | HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the instance region. The gateway policy is `permit` (default) or `review`. | <pre>map(object({<br/>    name                                = string<br/>    description                         = optional(string)<br/>    private_path_service_gateway_crn    = string<br/>    private_path_service_gateway_policy = optional(string, "permit")<br/>  }))</pre> | n/a | yes |
| <a name="input_hsm_server_ca_certificates"></a> [hsm\_server\_ca\_certificates](#input\_hsm\_server\_ca\_certificates) | The PEM server CA certificate of each path, keyed like `hsm_paths`. It is uploaded and activated for the path. | `map(string)` | n/a | yes |
| <a name="input_ibmcloud_api_key"></a> [ibmcloud\_api\_key](#input\_ibmcloud\_api\_key) | The IBM Cloud API key this account authenticates to | `string` | n/a | yes |

### Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_hsm_client_certificate_csr"></a> [hsm\_client\_certificate\_csr](#output\_hsm\_client\_certificate\_csr) | The CSR generated for the HSM client certificate. Sign it with the HSM partition CA, then provide the result in `hsm_client_certificate.signed_cert`. |
| <a name="output_hsm_destination_account_id"></a> [hsm\_destination\_account\_id](#output\_hsm\_destination\_account\_id) | The account ID generated by the HSM destination. This is the account that is granted access to the Private Path service gateways. |
| <a name="output_hsm_destination_health"></a> [hsm\_destination\_health](#output\_hsm\_destination\_health) | Health details of the HSM destination: the overall `health_state` and the `health_state` of each client certificate, HA group, path and server CA. The state is `not_configured` until the signed client certificate and at least one HA group are provided and the destination is applied. |
| <a name="output_hsm_destination_id"></a> [hsm\_destination\_id](#output\_hsm\_destination\_id) | The ID of the HSM destination. |
| <a name="output_hsm_path_health"></a> [hsm\_path\_health](#output\_hsm\_path\_health) | Provisioning and health state of each HSM path, keyed like `hsm_paths`. |
| <a name="output_hsm_path_ids"></a> [hsm\_path\_ids](#output\_hsm\_path\_ids) | Map of the HSM path IDs, keyed by the keys of `hsm_paths`. |
| <a name="output_secrets_manager_guid"></a> [secrets\_manager\_guid](#output\_secrets\_manager\_guid) | GUID of the Secrets Manager instance, used as the hostname when registering the client on the HSM. |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
