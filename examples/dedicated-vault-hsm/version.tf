terraform {
  required_version = ">= v1.9.0"

  # HSM destination resources are only available in the IBM provider from version 2.12.0
  required_providers {
    ibm = {
      source  = "IBM-Cloud/ibm"
      version = ">= 2.12.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0"
    }
  }
}
