# terraform-gcp

![GitHub Workflow Status (with branch)](https://img.shields.io/github/actions/workflow/status/pascalallen/terraform-gcp/ci.yml?branch=main)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D%201.5-844FBA?logo=terraform&logoColor=white)
![Google provider](https://img.shields.io/badge/hashicorp%2Fgoogle-~%3E%207.45-4285F4?logo=googlecloud&logoColor=white)
![GitHub](https://img.shields.io/github/license/pascalallen/terraform-gcp)

A minimal, self-contained Terraform configuration for Google Cloud: a custom VPC and a single Container-Optimized OS Compute Engine instance with an ephemeral public IP. It is a known-good reference for the `hashicorp/google` provider, Application Default Credentials auth, typed inputs and outputs, a committed dependency lock file, and the `init → plan → apply → destroy` loop — small enough to read in one sitting and to stand up and tear down in under two minutes.

## What it provisions

| Resource | Name | Notes |
|---|---|---|
| `google_compute_network.vpc_network` | `terraform-network` | Auto-mode VPC (one subnet per region). Ships with **no ingress firewall rules**. |
| `google_compute_instance.vm_instance` | `terraform-instance` | `e2-micro` by default, `cos-cloud/cos-stable` boot image, network tags `web` + `dev`, ephemeral external IP. |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5`
- [gcloud CLI](https://cloud.google.com/sdk/docs/install)
- A GCP project with billing enabled and the Compute Engine API turned on:

  ```bash
  gcloud services enable compute.googleapis.com --project <PROJECT_ID>
  ```

- Application Default Credentials for the provider to pick up:

  ```bash
  gcloud auth application-default login
  ```

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars   # set project = "<PROJECT_ID>"

terraform init
terraform plan
terraform apply

terraform output            # internal_ip + external_ip

terraform destroy           # tear everything down when done
```

`terraform.tfvars`, state files, and `.terraform/` are gitignored; `.terraform.lock.hcl` is committed so every machine and CI run resolves the same provider build.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | — (required) | GCP project ID to deploy into. |
| `region` | `string` | `us-central1` | Default region for regional resources. |
| `zone` | `string` | `us-central1-c` | Default zone for zonal resources (the VM lives here). |
| `machine_type` | `string` | `e2-micro` | Compute Engine machine type for the instance. |

## Outputs

| Name | Description |
|---|---|
| `internal_ip` | Internal (VPC) IP address of the instance. |
| `external_ip` | Ephemeral external IP address of the instance. |

## Notes

- **Reachability.** A custom VPC has no ingress rules, so the external IP answers nothing until a `google_compute_firewall` is added. The `web` / `dev` network tags exist as targets for exactly that — for example, a rule with `target_tags = ["web"]` allowing `tcp:80,443` from `0.0.0.0/0`.
- **Cost.** `e2-micro` is inside GCP's Always Free tier in eligible US regions (`us-central1` qualifies), but the boot disk and external IP are not necessarily free. Run `terraform destroy` when you are finished.
- **Upgrading the provider.** Bump the constraint in `versions.tf`, then refresh the lock file for every platform that runs this config:

  ```bash
  terraform init -upgrade
  terraform providers lock -platform=darwin_arm64 -platform=linux_amd64
  ```

## CI

Every push and pull request to `main` runs `terraform fmt -check`, `terraform init -backend=false`, and `terraform validate` on GitHub Actions. No cloud credentials are involved; CI never plans or applies.

## License

[MIT](LICENSE)
