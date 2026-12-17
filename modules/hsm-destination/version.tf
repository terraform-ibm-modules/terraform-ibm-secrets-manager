terraform {
  required_version = ">= 1.9.0"
  required_providers {
    ibm = {
      source = "IBM-Cloud/ibm"
      # Use "greater than or equal to" range in modules
      # HSM destination resources are available from provider 2.12.0
      version = ">= 2.12.0, < 3.0.0"
    }
  }
}
