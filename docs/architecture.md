# Architecture

This repository manages a single Hetzner Cloud VM that acts as a clean Docker host for manual workload installation.

## Components

- Terraform provisions the VM, firewall, and SSH key registration.
- cloud-init handles first-boot bootstrap only.
- Docker Engine and the Docker Compose plugin provide the runtime for whatever you install later.
- The `deploy` user is the default non-root operator account for SSH and Docker access.

## Host Shape

```text
Operator
  -> SSH
  -> Hetzner VM public IP
  -> Debian 12 host
  -> Docker Engine and Docker Compose
```

This repository does not define any application topology beyond that. There is no bundled reverse proxy, no predefined Docker network layout, and no application-specific storage convention.

## Why This Shape

- It keeps infrastructure simple and easy to audit.
- It avoids baking workload choices into Terraform.
- It gives you a reproducible base VM that can host Dockerized software installed manually later.
- It keeps the handoff to upstream application docs clean.

## Security Posture

- SSH key auth only
- inbound access limited to `22` by default
- no public HTTP or HTTPS listeners are created by this repository
- workload secrets and runtime configuration remain outside this repo’s scope

## Tradeoffs

- Simpler infrastructure comes at the cost of a single-host failure domain.
- Workload installation and updates are manual by design.
- You must define your own persistence, backup, and exposure model for the workload you install later.
