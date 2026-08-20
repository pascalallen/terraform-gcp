output "internal_ip" {
  description = "Internal (VPC) IP address of the instance."
  value       = google_compute_instance.vm_instance.network_interface[0].network_ip
}

output "external_ip" {
  description = "Ephemeral external IP address of the instance."
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
