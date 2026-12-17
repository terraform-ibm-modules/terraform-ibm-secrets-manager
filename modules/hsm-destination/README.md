# Secrets Manager HSM destination module

You can use this submodule to connect an existing Secrets Manager Vault Dedicated instance to an on-premises HSM (Thales Luna). It creates the HSM destination, its HA group, paths, Server CAs, client certificate, and applies the destination.

See [Configuring HSM destinations](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform).

### Two-step flow

The client certificate must be signed by your HSM CA outside of Terraform:

1. Apply with `client_certificate.signed_cert` unset. Read the CSR from the `client_certificate_csr` output.
2. Sign the CSR, set `client_certificate.signed_cert` to the signed PEM, and apply again. The certificate is activated and the destination is applied.

### Usage

```hcl
module "hsm_destination" {
  source                      = "terraform-ibm-modules/secrets-manager/ibm//modules/hsm-destination"
  version                     = "X.X.X" # Replace "X.X.X" with a release version to lock into a specific release
  existing_sm_instance_guid   = "xxXXxxXXxXxXXXXxxXxxxXXXXxXXXXX"
  existing_sm_instance_region = "us-south"
  destination_name            = "prod-hsm-destination"

  ha_group = {
    name           = "production-ha-group"
    group_label    = "prod_ha_group"
    group_serial   = "11323465009866"
    member_serials = ["1234567", "7654321"]
  }

  paths = {
    "hsm-node-1" = {
      crn = "crn:v1:bluemix:public:is:us-south:a/xxxx::private-path-service-gateway:xxxx"
      server_ca = {
        name        = "hsm1-server-ca"
        certificate = file("hsm1_server_ca.pem")
      }
    }
  }

  client_certificate = {
    name        = "hsm-client-cert"
    signed_cert = null # set to file("signed_client_cert.pem") on the second apply
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
### Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_ibm"></a> [ibm](#requirement\_ibm) | >= 2.12.0, < 3.0.0 |

### Modules

No modules.

### Resources

| Name | Type |
| ---- | ---- |
| [ibm_sm_hsm_client_certificate.client_certificate](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_client_certificate) | resource |
| [ibm_sm_hsm_client_certificate_activation.client_certificate_activation](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_client_certificate_activation) | resource |
| [ibm_sm_hsm_destination.destination](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_destination) | resource |
| [ibm_sm_hsm_destination_apply.destination_apply](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_destination_apply) | resource |
| [ibm_sm_hsm_ha_group.ha_group](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_ha_group) | resource |
| [ibm_sm_hsm_path.path](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_path) | resource |
| [ibm_sm_hsm_path_build.path_build](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_path_build) | resource |
| [ibm_sm_hsm_path_health_check.path_health_check](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_path_health_check) | resource |
| [ibm_sm_hsm_server_ca.server_ca](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_hsm_server_ca) | resource |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_apply_destination"></a> [apply\_destination](#input\_apply\_destination) | Whether to apply the destination configuration to the Vault instance. Takes effect only when `client_certificate.signed_cert` is set. | `bool` | `true` | no |
| <a name="input_client_certificate"></a> [client\_certificate](#input\_client\_certificate) | Client certificate of the HSM destination. On the first apply, leave `signed_cert` unset and get the CSR from the `client_certificate_csr` output. Sign it with your HSM CA, then set `signed_cert` to the signed PEM certificate and apply again to activate the certificate. | <pre>object({<br/>    name        = string<br/>    description = optional(string)<br/>    signed_cert = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_destination_description"></a> [destination\_description](#input\_destination\_description) | Optional description of the HSM destination. | `string` | `null` | no |
| <a name="input_destination_name"></a> [destination\_name](#input\_destination\_name) | Name of the HSM destination. | `string` | n/a | yes |
| <a name="input_existing_sm_instance_guid"></a> [existing\_sm\_instance\_guid](#input\_existing\_sm\_instance\_guid) | GUID of an existing Secrets Manager Vault Dedicated instance. | `string` | n/a | yes |
| <a name="input_existing_sm_instance_region"></a> [existing\_sm\_instance\_region](#input\_existing\_sm\_instance\_region) | Region of the existing Secrets Manager instance. | `string` | n/a | yes |
| <a name="input_ha_group"></a> [ha\_group](#input\_ha\_group) | HA group of the HSM destination. `group_label` and `group_serial` are immutable. | <pre>object({<br/>    name           = string<br/>    description    = optional(string)<br/>    group_label    = string<br/>    group_serial   = string<br/>    member_serials = list(string)<br/>  })</pre> | n/a | yes |
| <a name="input_paths"></a> [paths](#input\_paths) | Map of HSM paths, keyed by path name. Each path needs the CRN of the private path gateway used to reach the HSM, and the PEM Server CA certificate of that HSM. The Server CA is activated and the path is built. | <pre>map(object({<br/>    crn         = string<br/>    description = optional(string)<br/>    server_ca = object({<br/>      name        = string<br/>      description = optional(string)<br/>      certificate = string<br/>    })<br/>  }))</pre> | n/a | yes |
| <a name="input_run_path_health_check"></a> [run\_path\_health\_check](#input\_run\_path\_health\_check) | Whether to run a health check on every path after it is built. | `bool` | `false` | no |
| <a name="input_vendor"></a> [vendor](#input\_vendor) | HSM vendor. Immutable after creation. | `string` | `"thales_luna"` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_client_certificate_csr"></a> [client\_certificate\_csr](#output\_client\_certificate\_csr) | PEM CSR of the client certificate. Sign it with your HSM CA and pass the result as `client_certificate.signed_cert`. |
| <a name="output_client_certificate_id"></a> [client\_certificate\_id](#output\_client\_certificate\_id) | ID of the client certificate. |
| <a name="output_destination_applied"></a> [destination\_applied](#output\_destination\_applied) | Whether the destination configuration was applied to the Vault instance. |
| <a name="output_destination_id"></a> [destination\_id](#output\_destination\_id) | ID of the HSM destination. |
| <a name="output_ha_group_id"></a> [ha\_group\_id](#output\_ha\_group\_id) | ID of the HA group. |
| <a name="output_path_ids"></a> [path\_ids](#output\_path\_ids) | Map of path name to path ID. |
| <a name="output_server_ca_ids"></a> [server\_ca\_ids](#output\_server\_ca\_ids) | Map of path name to Server CA ID. |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

### Required IAM access policies

You need the following permissions to run this module.

- Service
  - **Secrets Manager** service
    - `Manager` service access
