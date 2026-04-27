# Hetzner Docker VM Bootstrap

This repo provisions a single Hetzner Cloud VM with Terraform and bootstraps it into a clean Docker host. It stops at infrastructure: after `terraform apply`, you have a Debian 12 server with Docker, Docker Compose, SSH access, and a non-root deploy user ready for manual workload installation.

This version is intentionally generic so you can follow the upstream OpenClaw installation docs yourself, starting from cloning the OpenClaw repository on the VM.

## What This Repo Does

- provisions one Debian 12 VM in Hetzner Cloud
- registers your SSH public key with Hetzner
- creates a firewall that allows SSH access only
- installs Docker Engine and the Docker Compose plugin
- creates a `deploy` user with passwordless `sudo`
- adds `deploy` to the `docker` group

## What This Repo Does Not Do

- clone, configure, or run OpenClaw
- expose any public HTTP or HTTPS services
- create reverse-proxy, DNS, or TLS configuration
- pre-create application-specific storage layouts

## Prerequisites

- a Hetzner Cloud project and API token
- an SSH keypair; you will provide the public key to Terraform
- Docker with the Docker Compose plugin on your workstation
- Git access from the VM if you plan to clone private repositories there

## Repository Layout

- [infra/main.tf](infra/main.tf)
- [infra/cloud-init.yaml.tftpl](infra/cloud-init.yaml.tftpl)
- [infra/terraform.tfvars.example](infra/terraform.tfvars.example)
- [ops/bootstrap-check.sh](ops/bootstrap-check.sh)
- [docs/deployment.md](docs/deployment.md)

## Quick Start

1. Copy [infra/terraform.tfvars.example](infra/terraform.tfvars.example) to `infra/terraform.tfvars` and set:
   - `hcloud_token`
   - `ssh_public_key_path` or `ssh_public_key`
   - your preferred server settings
   - optionally `ssh_allowed_cidrs` if you want to restrict SSH to specific IP ranges
2. Provision the VM:

   ```bash
   make terraform-init
   make terraform-plan
   make terraform-apply
   ```

3. Check the server IP and SSH in:

   ```bash
   make ip
   make ssh
   ```

4. Verify bootstrap on the VM:

   ```bash
   docker --version
   docker compose version
   test -f /var/lib/bootstrap-complete && echo "bootstrap marker ok"
   ```

5. If you want to run the repo’s validation script on the VM:

   ```bash
   git clone <your-repo-url> cloud_vm_setup
   cd cloud_vm_setup
   ./ops/bootstrap-check.sh
   ```

6. After that, stop using this repo and follow the upstream OpenClaw docs manually from the OpenClaw repository clone step onward:
   - [OpenClaw install overview](https://docs.openclaw.ai/install)
   - [OpenClaw Docker guide](https://docs.openclaw.ai/install/docker)
   - [OpenClaw Hetzner guide](https://docs.openclaw.ai/install/hetzner)

## Provisioned Infrastructure

The Terraform stack creates:

- one `hcloud_ssh_key`
- one `hcloud_firewall`
- one `hcloud_server`

The bootstrap process installs Docker Engine, the Docker Compose plugin, `git`, `curl`, `ca-certificates`, `bash`, and `sudo`, then configures the `deploy` user for SSH and Docker access.

If you omit `ssh_allowed_cidrs`, the firewall allows SSH from anywhere by default. That is convenient for dynamic home IPs, but narrower CIDRs are safer when you have them.

The repo defaults target `cpx22` in `nbg1`, which is a reasonable current starting point for a lightweight Docker host.

## Local Tooling

Infrastructure commands run through [docker-compose.tools.yml](docker-compose.tools.yml), so you do not need Terraform installed locally.

The example tfvars file prefers an inline public key because it works cleanly in the Dockerized workflow without depending on Docker Desktop file-sharing rules:

```hcl
ssh_public_key = "ssh-ed25519 AAAA...replace-me"
```

If you would rather use a mounted public-key file, run commands with a Docker-shared directory:

```bash
HOST_SSH_DIR=$HOME/.ssh make terraform-plan
```

Then set:

```hcl
ssh_public_key_path = "/host-ssh/id_ed25519.pub"
```

## SSH Into The Machine

The default SSH user is `deploy`. Terraform outputs a ready-to-use command after apply:

```bash
make ssh
```

You can also inspect the IPs directly:

```bash
make ip
make ip6
```

If you want to force a specific identity file, pass it through `SSH_ARGS`:

```bash
make ssh SSH_ARGS='-i ~/.ssh/id_ed25519_hetzner'
```

If you need to rebuild the VM from scratch, there is also:

```bash
make terraform-destroy
```

If `enable_delete_protection = true`, disable it with a normal `make terraform-apply` first, then destroy.

## Limitations

- This is a single-VM design; host failure still causes downtime.
- Workload installation and lifecycle management are manual by design.
- There is no reverse proxy, DNS automation, secret manager, or CI/CD pipeline included.
- This repo prepares the host only. OpenClaw and any other workload remain outside its scope.

More detail:

- [docs/architecture.md](docs/architecture.md)
- [docs/deployment.md](docs/deployment.md)
- [docs/troubleshooting.md](docs/troubleshooting.md)
- [docs/troubleshooting.md](docs/troubleshooting.md)
