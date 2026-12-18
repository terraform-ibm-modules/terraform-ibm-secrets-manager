terraform {
  required_version = ">= v1.9.0"
  required_providers {
    # Use "greater than or equal to" range in modules
    # The `ibm_sm_hsm_*` resources used by the `hsm` submodule are available from provider version 2.12.0
    ibm = {
      source  = "IBM-Cloud/ibm"
      version = ">= 2.12.0, < 3.0.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.1, < 1.0.0"
    }
  }
}
