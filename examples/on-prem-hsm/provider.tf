provider "ibm" {
  ibmcloud_api_key = var.ibmcloud_api_key
  region           = split(":", var.existing_sm_instance_crn)[5]
}
