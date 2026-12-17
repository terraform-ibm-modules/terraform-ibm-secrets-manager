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

You also need the certificate and private key of the CA that the HSM trusts for client certificates. The module signs the client certificate CSR with this CA and activates it, so everything is done in a single apply. The CA private key is stored in the Terraform state, so keep the state encrypted and access restricted.

The following resources are provisioned by this example:

- A new resource group, if an existing one is not passed in.
- A `dedicated` plan instance of Secrets Manager.
- An HSM destination with one HA group, one path with its active Server CA, and an active client certificate. The destination is applied to the Vault instance.
