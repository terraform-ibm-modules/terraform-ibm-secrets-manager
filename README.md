# Secrets Manager module


[![Graduated (Supported)](https://img.shields.io/badge/Status-Graduated%20(Supported)-brightgreen)](https://terraform-ibm-modules.github.io/documentation/#/badge-status)
[![latest release](https://img.shields.io/github/v/release/terraform-ibm-modules/terraform-ibm-secrets-manager?logo=GitHub&sort=semver)](https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/releases/latest)
[![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen?logo=pre-commit&logoColor=white)](https://github.com/pre-commit/pre-commit)
[![Renovate enabled](https://img.shields.io/badge/renovate-enabled-brightgreen.svg)](https://renovatebot.com/)
[![semantic-release](https://img.shields.io/badge/%20%20%F0%9F%93%A6%F0%9F%9A%80-semantic--release-e10079.svg)](https://github.com/semantic-release/semantic-release)
[![Terraform Registry](https://img.shields.io/badge/terraform-registry-623CE4?logo=terraform)](https://registry.terraform.io/modules/terraform-ibm-modules/secrets-manager/ibm/latest)

<!-- Add a description of module(s) in this repo -->
This module is used to provision and configure an IBM Cloud [Secrets Manager](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-getting-started) instance.


<!-- Below content is automatically populated via pre-commit hook -->
<!-- BEGIN OVERVIEW HOOK -->
## Overview
<ul>
  <li><a href="#terraform-ibm-secrets-manager">terraform-ibm-secrets-manager</a></li>
  <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/modules">Submodules</a>
    <ul>
      <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/modules/fscloud">fscloud</a></li>
      <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/modules/hsm">hsm</a></li>
      <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/modules/secrets">secrets</a></li>
    </ul>
  </li>
  <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples">Examples</a>
    <ul>
      <li>
        <a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/advanced">Advanced example</a>
        <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-advanced-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/advanced"><img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics" style="height: 16px; vertical-align: text-bottom; margin-left: 5px;"></a>
      </li>
      <li>
        <a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/basic">Basic example</a>
        <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-basic-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/basic"><img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics" style="height: 16px; vertical-align: text-bottom; margin-left: 5px;"></a>
      </li>
      <li>
        <a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/dedicated-vault">On-premises HSM example</a>
        <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-dedicated-vault-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/dedicated-vault"><img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics" style="height: 16px; vertical-align: text-bottom; margin-left: 5px;"></a>
      </li>
      <li>
        <a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/fscloud">Financial Services Cloud profile example with KYOK encryption</a>
        <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-fscloud-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/fscloud"><img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics" style="height: 16px; vertical-align: text-bottom; margin-left: 5px;"></a>
      </li>
      <li>
        <a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/on-prem-hsm">On-premises HSM example</a>
        <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-on-prem-hsm-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/on-prem-hsm"><img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics" style="height: 16px; vertical-align: text-bottom; margin-left: 5px;"></a>
      </li>
    </ul>
    ℹ️ Ctrl/Cmd+Click or right-click on the Schematics deploy button to open in a new tab.
  </li>
  <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/solutions">Deployable Architectures</a>
    <ul>
      <li><a href="https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/solutions/fully-configurable">Cloud automation for Secrets Manager (Fully configurable)</a></li>
    </ul>
  </li>
  <li><a href="#contributing">Contributing</a></li>
</ul>
<!-- END OVERVIEW HOOK -->

## terraform-ibm-secrets-manager

### Usage

```hcl
provider "ibm" {
  ibmcloud_api_key     = "XXXXXXXXXXXXXX"  # pragma: allowlist secret
  region               = "us-south"
}

module "secrets_manager" {
  source               = "terraform-ibm-modules/secrets-manager/ibm"
  version              = "X.X.X"  # Replace "X.X.X" with a release version to lock into a specific release
  resource_group_id    = "xxXXxxXXxXxXXXXxxXxxxXXXXxXXXXX"
  region               = "us-south"
  secrets_manager_name = "my-secrets-manager"
  sm_service_plan      = "trial"
}
```

### Vault Dedicated plan

Setting `sm_service_plan = "dedicated"` provisions a Vault Dedicated instance, which is a Vault Enterprise cluster. It is only available in the `us-south`, `eu-de` and `eu-fr2` regions and is billed per instance.

The `dedicated` plan does not expose the Secrets Manager API, so the module does not create the IAM credentials authorization policies for it, and the `secrets` and `enable_event_notification` inputs are not supported. Secrets, secrets engines, auth methods and policies are configured with the [HashiCorp Vault provider](https://registry.terraform.io/providers/hashicorp/vault/latest/docs), authenticated with a Vault admin token generated by the IBM provider (`ibm_sm_admin_token`). See the [dedicated-vault example](./examples/dedicated-vault). Only the basic instance creation has been tested with this plan. Other inputs such as `kms_encryption_enabled`, `access_tags` and `cbr_rules` have not been verified against it.

### On-premises HSM (Vault Dedicated)

Setting `enable_hsm = true` and passing the `hsm_*` inputs connects a Vault Dedicated instance to on-premises Thales Luna HSMs. It works with a new `dedicated` plan instance, or with an existing Vault Dedicated instance that is passed by CRN in `existing_sm_instance_crn`. The resources are created by the [`hsm` submodule](./modules/hsm), which can also be used on its own. See the [on-prem-hsm example](./examples/on-prem-hsm) and the [IBM Cloud documentation](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform).

#### Prerequisites

Complete the [prerequisites in the IBM Cloud documentation](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#hsm-before-you-begin). This module also requires:

- IBM provider `>= 2.12.0, < 3.0.0`.
- `bash` and `curl` where Terraform runs, for the path health check.
- A separate Private Path service gateway for each path, in the same region as the Secrets Manager instance. The module does not create the gateways, Direct Link or load balancers.

For quotas and rate limits, see the [IBM Cloud documentation](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform).

```hcl
module "secrets_manager" {
  source                   = "terraform-ibm-modules/secrets-manager/ibm"
  version                  = "X.X.X" # Replace "X.X.X" with a release version to lock into a specific release
  resource_group_id        = null    # not used when passing `existing_sm_instance_crn`
  secrets_manager_name     = "existing"
  existing_sm_instance_crn = "crn:v1:bluemix:public:secrets-manager:us-south:a/<account-id>:<instance-guid>::"

  enable_hsm      = true
  hsm_destination = { name = "hsm-destination" }
  hsm_paths = {
    node_1 = {
      name                             = "hsm-node-1"
      private_path_service_gateway_crn = "<private-path-service-gateway-crn>"
      # private_path_service_gateway_policy = "review" # default is "permit"
    }
  }
  hsm_server_ca_certificates = { node_1 = file("server-ca-1.pem") }
  hsm_client_certificate = {
    name = "sm-hsm-client-cert"
    # Apply 1: leave signed_cert unset
    # Apply 2: after signing the CSR, set signed_cert, then apply again
    # signed_cert = file("signed-client-cert.pem")
  }
  hsm_ha_groups = {
    ha_group_1 = {
      name           = "hsm-ha-group"
      group_label    = "<ha-group-label>"
      group_serial   = "<ha-group-serial>"
      member_serials = ["<partition-serial-1>", "<partition-serial-2>"]
    }
  }
}

output "hsm_client_certificate_csr" {
  value     = module.secrets_manager.hsm_client_certificate_csr
  sensitive = true
}

output "secrets_manager_guid" {
  value = module.secrets_manager.secrets_manager_guid
}

output "hsm_destination_health" {
  value = module.secrets_manager.hsm_destination_health
}
```

#### Deployment workflow

Deployment takes two applies, because the client certificate is signed outside of Terraform:

1. **First apply**: leave `hsm_client_certificate.signed_cert` unset. If a path policy is `review`, approve the connection while the health check runs.
2. **Sign and register**: sign the CSR (`hsm_client_certificate_csr` output) with the partition CA, and register the client on each HSM appliance.
3. **Second apply**: set `signed_cert` and apply again, then check the `hsm_destination_health` output.

For detailed steps, see the [`hsm` submodule](./modules/hsm). The root module inputs have an `hsm_` prefix.

## Required IAM access policies
You need the following permissions to run this module.

- Account Management
    - **Resource Group** service
        - `Viewer` platform access
    - IAM Services
        - **Secrets Manager** service
            - `Administrator` platform access
            - `Manager` service access


<!-- Below content is automatically populated via pre-commit hook -->
<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
### Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= v1.9.0 |
| <a name="requirement_ibm"></a> [ibm](#requirement\_ibm) | >= 2.12.0, < 3.0.0 |
| <a name="requirement_time"></a> [time](#requirement\_time) | >= 0.9.1, < 1.0.0 |

### Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_cbr_rule"></a> [cbr\_rule](#module\_cbr\_rule) | terraform-ibm-modules/cbr/ibm//modules/cbr-rule-module | 1.37.8 |
| <a name="module_hsm"></a> [hsm](#module\_hsm) | ./modules/hsm | n/a |
| <a name="module_kms_key_crn_parser"></a> [kms\_key\_crn\_parser](#module\_kms\_key\_crn\_parser) | terraform-ibm-modules/common-utilities/ibm//modules/crn-parser | 1.9.0 |
| <a name="module_secrets"></a> [secrets](#module\_secrets) | ./modules/secrets | n/a |

### Resources

| Name | Type |
| ---- | ---- |
| [ibm_iam_authorization_policy.en_policy](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_authorization_policy) | resource |
| [ibm_iam_authorization_policy.iam_groups_policy](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_authorization_policy) | resource |
| [ibm_iam_authorization_policy.iam_identity_policy](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_authorization_policy) | resource |
| [ibm_iam_authorization_policy.kms_policy](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_authorization_policy) | resource |
| [ibm_iam_authorization_policy.secrets_manager_hpcs_policy](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_authorization_policy) | resource |
| [ibm_resource_instance.secrets_manager_instance](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/resource_instance) | resource |
| [ibm_resource_tag.secrets_manager_tag](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/resource_tag) | resource |
| [ibm_sm_en_registration.sm_en_registration](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_en_registration) | resource |
| [time_sleep.wait_for_authorization_policy](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [time_sleep.wait_for_sm_hpcs_authorization_policy](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [ibm_iam_access_tag.access_tags](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/iam_access_tag) | data source |
| [ibm_resource_instance.sm_instance](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/resource_instance) | data source |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_tags"></a> [access\_tags](#input\_access\_tags) | Add access management tags to the Secrets Manager instance to control access. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#create-access-console). Only applies when creating a new Secrets Manager instance. Access tags cannot be applied to existing instances via this module as it would replace any existing access tags. | `list(string)` | `[]` | no |
| <a name="input_allowed_network"></a> [allowed\_network](#input\_allowed\_network) | The types of service endpoints to set on the Secrets Manager instance. Possible values are `private-only` or `public-and-private`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-endpoints#service-endpoints). | `string` | `"public-and-private"` | no |
| <a name="input_cbr_rules"></a> [cbr\_rules](#input\_cbr\_rules) | The context-based restrictions rule to create. Only one rule is allowed. | <pre>list(object({<br/>    description = string<br/>    account_id  = string<br/>    rule_contexts = list(object({<br/>      attributes = optional(list(object({<br/>        name  = string<br/>        value = string<br/>    }))) }))<br/>    enforcement_mode = string<br/>    operations = optional(list(object({<br/>      api_types = list(object({<br/>        api_type_id = string<br/>      }))<br/>    })))<br/>  }))</pre> | `[]` | no |
| <a name="input_enable_event_notification"></a> [enable\_event\_notification](#input\_enable\_event\_notification) | Set to true to enable lifecycle notifications for your Secrets Manager instance by connecting an Event Notifications service. When set to `true`, a value must be passed for `existing_en_instance_crn` and `existing_sm_instance_crn` must be set to `null`. | `bool` | `false` | no |
| <a name="input_enable_hsm"></a> [enable\_hsm](#input\_enable\_hsm) | Set to `true` to connect a Vault Dedicated instance to on-premises Thales Luna HSMs. Requires `hsm_destination`, `hsm_paths`, `hsm_server_ca_certificates`, `hsm_client_certificate` and `hsm_ha_groups`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform) | `bool` | `false` | no |
| <a name="input_endpoint_type"></a> [endpoint\_type](#input\_endpoint\_type) | The type of endpoint (public or private) to connect to the Secrets Manager API. The Terraform provider uses this endpoint type to interact with the Secrets Manager API and configure Event Notifications. | `string` | `"public"` | no |
| <a name="input_existing_en_instance_crn"></a> [existing\_en\_instance\_crn](#input\_existing\_en\_instance\_crn) | The CRN of the Event Notifications service to enable lifecycle notifications for your Secrets Manager instance. | `string` | `null` | no |
| <a name="input_existing_sm_instance_crn"></a> [existing\_sm\_instance\_crn](#input\_existing\_sm\_instance\_crn) | An existing Secrets Manager instance CRN. If not provided, a new instance is created. | `string` | `null` | no |
| <a name="input_hsm_client_certificate"></a> [hsm\_client\_certificate](#input\_hsm\_client\_certificate) | Client certificate for the HSM. Leave `signed_cert` unset on the first apply, sign the CSR output with the partition CA, then set it and apply again. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#signing-csr-registering-client-hsm) | <pre>object({<br/>    name        = string<br/>    signed_cert = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_hsm_destination"></a> [hsm\_destination](#input\_hsm\_destination) | The HSM destination to create. Only the `thales_luna` vendor is supported. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#creating-hsm-destination) | <pre>object({<br/>    name        = string<br/>    vendor      = optional(string, "thales_luna")<br/>    description = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_hsm_ha_groups"></a> [hsm\_ha\_groups](#input\_hsm\_ha\_groups) | HA groups of HSM partitions, keyed by a short name. `group_label` and `group_serial` cannot be changed later. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#creating-hsm-ha-groups) | <pre>map(object({<br/>    name           = string<br/>    group_label    = string<br/>    group_serial   = string<br/>    member_serials = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_hsm_path_poll_interval_seconds"></a> [hsm\_path\_poll\_interval\_seconds](#input\_hsm\_path\_poll\_interval\_seconds) | The number of seconds between two health checks of a path. | `number` | `20` | no |
| <a name="input_hsm_path_poll_timeout_seconds"></a> [hsm\_path\_poll\_timeout\_seconds](#input\_hsm\_path\_poll\_timeout\_seconds) | Maximum time, in seconds, to wait for each path to complete. With the `review` policy, approve the connection within this time, or approve it and run the apply again. | `number` | `900` | no |
| <a name="input_hsm_paths"></a> [hsm\_paths](#input\_hsm\_paths) | HSM paths, keyed by a short name. Each path is one HSM appliance behind an existing Private Path service gateway in the instance region. The gateway policy is `permit` (default) or `review`. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#adding-hsm-paths) | <pre>map(object({<br/>    name                                = string<br/>    description                         = optional(string)<br/>    private_path_service_gateway_crn    = string<br/>    private_path_service_gateway_policy = optional(string, "permit")<br/>  }))</pre> | `{}` | no |
| <a name="input_hsm_server_ca_certificates"></a> [hsm\_server\_ca\_certificates](#input\_hsm\_server\_ca\_certificates) | The PEM server CA certificate of each path, keyed like `hsm_paths`. It is uploaded and activated for the path. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform#adding-server-ca) | `map(string)` | `{}` | no |
| <a name="input_is_hpcs_key"></a> [is\_hpcs\_key](#input\_is\_hpcs\_key) | Set to `true` if the key provided through the `kms_key_crn` is a Hyper Protect Crypto Services key. | `bool` | `false` | no |
| <a name="input_kms_encryption_enabled"></a> [kms\_encryption\_enabled](#input\_kms\_encryption\_enabled) | Set to `true` to control the encryption keys that are used to encrypt the data that you store in Secrets Manager. If set to `false`, the data that you store is encrypted at rest by using envelope encryption. For more details, go to  [About customer-managed keys](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-mng-data&interface=ui#about-encryption). | `bool` | `false` | no |
| <a name="input_kms_key_crn"></a> [kms\_key\_crn](#input\_kms\_key\_crn) | The root key CRN of a Key Protect key that you want to use for encryption. Only used if `kms_encryption_enabled` is set to `true`. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | The region where the instance is created. Not required if passing a value for `existing_sm_instance_crn`. | `string` | `null` | no |
| <a name="input_resource_group_id"></a> [resource\_group\_id](#input\_resource\_group\_id) | The ID of the resource group that contains the Secrets Manager instance. | `string` | n/a | yes |
| <a name="input_resource_tags"></a> [resource\_tags](#input\_resource\_tags) | Add user resource tags to the Secrets Manager instance to organize, track, and manage costs. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#tag-types). | `list(string)` | `[]` | no |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | Secret Manager secrets configurations. | <pre>list(object({<br/>    secret_group_name        = string<br/>    secret_group_description = optional(string)<br/>    existing_secret_group    = optional(bool, false)<br/>    create_access_group      = optional(bool, false)<br/>    access_group_name        = optional(string)<br/>    access_group_roles       = optional(list(string))<br/>    access_group_tags        = optional(list(string))<br/>    secrets = optional(list(object({<br/>      secret_name                                 = string<br/>      secret_description                          = optional(string)<br/>      secret_type                                 = optional(string)<br/>      imported_cert_certificate                   = optional(string)<br/>      imported_cert_private_key                   = optional(string)<br/>      imported_cert_intermediate                  = optional(string)<br/>      secret_username                             = optional(string)<br/>      secret_labels                               = optional(list(string), [])<br/>      secret_payload_password                     = optional(string, "")<br/>      secret_auto_rotation                        = optional(bool, true)<br/>      secret_auto_rotation_unit                   = optional(string, "day")<br/>      secret_auto_rotation_interval               = optional(number, 89)<br/>      service_credentials_ttl                     = optional(string, "7776000") # 90 days<br/>      service_credentials_source_service_crn      = optional(string)<br/>      service_credentials_source_service_role_crn = optional(string)<br/>      service_credentials_parameters              = optional(map(string))<br/>      custom_credentials_configurations           = optional(string)<br/>      custom_credentials_parameters               = optional(bool, false)<br/>      job_parameters = optional(object({<br/>        integer_values = optional(map(number))<br/>        string_values  = optional(map(string))<br/>        boolean_values = optional(map(bool))<br/>      }), {})<br/>    })))<br/>  }))</pre> | `[]` | no |
| <a name="input_secrets_manager_name"></a> [secrets\_manager\_name](#input\_secrets\_manager\_name) | The name of the Secrets Manager instance to create | `string` | n/a | yes |
| <a name="input_skip_en_iam_authorization_policy"></a> [skip\_en\_iam\_authorization\_policy](#input\_skip\_en\_iam\_authorization\_policy) | Set to true to skip creating an IAM authorization policy that permits all Secrets Manager instances (scoped to the resource group) an 'Event Source Manager' role to the given Event Notifications instance passed in the `existing_en_instance_crn` input variable. No policy is created if `enable_event_notification` is set to `false`. | `bool` | `false` | no |
| <a name="input_skip_iam_authorization_policy"></a> [skip\_iam\_authorization\_policy](#input\_skip\_iam\_authorization\_policy) | Whether to skip creating the IAM authorization policies that are required to enable the IAM credentials engine. If set to `false`, policies are created that grant the Secrets Manager instance 'Operator' access to the IAM identity service, and 'Groups Service Member Manager' access to the IAM groups service. | `bool` | `false` | no |
| <a name="input_skip_kms_iam_authorization_policy"></a> [skip\_kms\_iam\_authorization\_policy](#input\_skip\_kms\_iam\_authorization\_policy) | Whether to skip creating the IAM authorization policies that are required to enable the IAM credentials engine. If set to false, policies are created that grant the Secrets Manager instance 'Operator' access to the IAM identity service, and 'Groups Service Member Manager' access to the IAM groups service. | `bool` | `false` | no |
| <a name="input_sm_service_plan"></a> [sm\_service\_plan](#input\_sm\_service\_plan) | The Secrets Manager plan to provision. Possible values are `standard`, `trial` or `dedicated`. The `dedicated` plan provisions a Vault Dedicated (Vault Enterprise) instance that is configured with the HashiCorp Vault provider instead of the Secrets Manager API, so it does not support `secrets`, IAM credentials authorization policies or Event Notifications. See the `dedicated-vault` example. Not used if passing a value for `existing_sm_instance_crn`. | `string` | `"standard"` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_hsm_client_certificate_csr"></a> [hsm\_client\_certificate\_csr](#output\_hsm\_client\_certificate\_csr) | The CSR generated for the HSM client certificate. Sign it with the HSM partition CA, then provide the result in `hsm_client_certificate.signed_cert`. |
| <a name="output_hsm_destination_account_id"></a> [hsm\_destination\_account\_id](#output\_hsm\_destination\_account\_id) | The account ID generated by the HSM destination, used in the account policy of each Private Path service gateway. |
| <a name="output_hsm_destination_health"></a> [hsm\_destination\_health](#output\_hsm\_destination\_health) | Health of the HSM destination and its client certificate, HA groups, paths and server CAs. `null` until the signed client certificate and at least one HA group are provided and the destination is applied. |
| <a name="output_hsm_destination_id"></a> [hsm\_destination\_id](#output\_hsm\_destination\_id) | The ID of the HSM destination. |
| <a name="output_hsm_path_health"></a> [hsm\_path\_health](#output\_hsm\_path\_health) | Provisioning and health state of each HSM path, keyed like `hsm_paths`. |
| <a name="output_hsm_path_ids"></a> [hsm\_path\_ids](#output\_hsm\_path\_ids) | Map of the HSM path IDs, keyed by the keys of `hsm_paths`. |
| <a name="output_secret_groups"></a> [secret\_groups](#output\_secret\_groups) | IDs of the secret groups. `null` for the `dedicated` plan. |
| <a name="output_secrets"></a> [secrets](#output\_secrets) | List of Secrets Manager secret configuration data. `null` for the `dedicated` plan. |
| <a name="output_secrets_manager_crn"></a> [secrets\_manager\_crn](#output\_secrets\_manager\_crn) | CRN of the Secrets Manager instance |
| <a name="output_secrets_manager_guid"></a> [secrets\_manager\_guid](#output\_secrets\_manager\_guid) | GUID of Secrets Manager instance |
| <a name="output_secrets_manager_id"></a> [secrets\_manager\_id](#output\_secrets\_manager\_id) | ID of the Secrets Manager instance |
| <a name="output_secrets_manager_name"></a> [secrets\_manager\_name](#output\_secrets\_manager\_name) | Name of the Secrets Manager instance |
| <a name="output_secrets_manager_region"></a> [secrets\_manager\_region](#output\_secrets\_manager\_region) | Region of the Secrets Manager instance |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

<!-- Leave this section as is so that your module has a link to local development environment set up steps for contributors to follow -->
## Contributing

You can report issues and request features for this module in GitHub issues in the module repo. See [Report an issue or request a feature](https://github.com/terraform-ibm-modules/.github/blob/main/.github/SUPPORT.md).

To set up your local development environment, see [Local development setup](https://terraform-ibm-modules.github.io/documentation/#/local-dev-setup) in the project documentation.
