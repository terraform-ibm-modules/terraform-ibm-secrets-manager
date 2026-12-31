terraform {
  required_version = ">= 1.9.0"
  required_providers {
    ibm = {
      source = "IBM-Cloud/ibm"
      # The `ibm_sm_hsm_*` resources are available from provider version 2.12.0
      # Use "greater than or equal to" range in modules
      version = ">= 2.12.0, < 3.0.0"
    }
  }
}
