variable "fqdn" {
  description = "FQDN of the Zentral tenant"
  type        = string
}

variable "api_token" {
  description = "Zentral API token"
  type        = string
  sensitive   = true
}

# MDM DEP enrollment

variable "dep_virtual_server_name" {
  description = "Name of the DEP virtual server (the MDM server in Apple Business Manager). Leave unset for no DEP enrollment."
  type        = string
  default     = null
}

variable "dep_realm_name" {
  description = "Name of the realm used to authenticate the users in Setup Assistant. Leave unset for no authentication. Only used with dep_virtual_server_name."
  type        = string
  default     = null
}

# Osquery

variable "osquery_default_compliance_check_interval" {
  description = "Default Osquery compliance check scheduling interval in seconds"
  type        = number
  default     = 3600
}
