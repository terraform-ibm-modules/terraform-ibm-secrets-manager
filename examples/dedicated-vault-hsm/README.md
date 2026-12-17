# Dedicated Vault with HSM destination example

<!-- BEGIN SCHEMATICS DEPLOY HOOK -->
<p>
  <a href="https://cloud.ibm.com/schematics/workspaces/create?workspace_name=secrets-manager-dedicated-vault-hsm-example&repository=https://github.com/terraform-ibm-modules/terraform-ibm-secrets-manager/tree/main/examples/dedicated-vault-hsm">
    <img src="https://img.shields.io/badge/Deploy%20with%20IBM%20Cloud%20Schematics-0f62fe?style=flat&logo=ibm&logoColor=white&labelColor=0f62fe" alt="Deploy with IBM Cloud Schematics">
  </a><br>
  ℹ️ Ctrl/Cmd+Click or right-click on the Schematics deploy button to open in a new tab.
</p>
<!-- END SCHEMATICS DEPLOY HOOK -->

An example that provisions a Vault Dedicated plan instance of Secrets Manager and connects it to an on-premises Thales Luna HSM. [Learn more](https://cloud.ibm.com/docs/secrets-manager?topic=secrets-manager-vault-dedicated-hsm-destinations&interface=terraform).

You need an HSM reachable through a private path gateway, its HA group label, serial numbers and Server CA certificate.

The client certificate must be signed by your HSM CA outside of Terraform, so the example runs in two steps:

1. Apply without `hsm_client_signed_cert`. Read the CSR from the `hsm_client_certificate_csr` output.
2. Sign the CSR, set `hsm_client_signed_cert` to the signed PEM certificate, and apply again. The certificate is activated and the destination is applied to the Vault instance.

The following resources are provisioned by this example:

- A new resource group, if an existing one is not passed in.
- A `dedicated` plan instance of Secrets Manager.
- An HSM destination with one HA group, one path with its active Server CA, and a client certificate.
