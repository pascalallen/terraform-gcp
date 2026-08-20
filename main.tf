provider "google" {
  project = var.project
  region  = var.region
  zone    = var.zone
}

# Custom VPC. Auto-mode creates one subnet per region; it ships with no
# ingress firewall rules, so nothing is reachable until rules are added.
resource "google_compute_network" "vpc_network" {
  name = "terraform-network"
}

# Single Container-Optimized OS instance with an ephemeral external IP.
# The network tags are targets for future google_compute_firewall rules.
resource "google_compute_instance" "vm_instance" {
  name         = "terraform-instance"
  machine_type = var.machine_type
  tags         = ["web", "dev"]

  boot_disk {
    initialize_params {
      image = "cos-cloud/cos-stable"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network.name

    # Empty block = allocate an ephemeral external IP.
    access_config {
    }
  }
}
