variable "project" {
  description = "GCP project ID to deploy into."
  type        = string
}

variable "region" {
  description = "Default region for regional resources."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Default zone for zonal resources (the VM lives here)."
  type        = string
  default     = "us-central1-c"
}

variable "machine_type" {
  description = "Compute Engine machine type for the instance."
  type        = string
  default     = "e2-micro"
}
