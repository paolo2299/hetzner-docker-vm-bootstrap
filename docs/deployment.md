# Deployment Walkthrough

## 1. Set Terraform Variables

Copy the example tfvars file:

```bash
cp infra/terraform.tfvars.example infra/terraform.tfvars
```

Set at minimum:

- `hcloud_token`
- `ssh_public_key_path` or `ssh_public_key`
- `ssh_allowed_cidrs` only if you want to restrict SSH access to specific IP ranges

The example tfvars file uses `ssh_public_key` inline because it works without any host-path sharing.
If you omit `ssh_allowed_cidrs`, the firewall defaults to allowing SSH from anywhere.
The current example defaults use `server_type = "cpx22"` and `server_location = "nbg1"` as a reasonable starting point.

## 2. Provision The Infrastructure

```bash
make terraform-init
make terraform-plan
make terraform-apply
```

Capture the outputs:

```bash
make terraform-output
make ip
make ssh
```

If you prefer `ssh_public_key_path`, mount a Docker-shared directory that contains the public key:

```bash
HOST_SSH_DIR=/path/to/your/keys make terraform-plan
```

When you use a mounted file, point Terraform at the container path:

```hcl
ssh_public_key_path = "/host-ssh/id_ed25519.pub"
```

## 3. SSH Into The VM

Use the Terraform output, or:

```bash
ssh deploy@<server-ipv4>
```

## 4. Verify Bootstrap

On the VM:

```bash
docker --version
docker compose version
test -f /var/lib/bootstrap-complete && echo "bootstrap marker ok"
id
```

You can also validate with the helper script after cloning this repository onto the VM:

```bash
git clone <your-repo-url> cloud_vm_setup
cd cloud_vm_setup
./ops/bootstrap-check.sh
```

## 5. Manual Workload Install Starts Here

This repository stops here by design. Once the VM is reachable and Docker is working, follow the upstream workload documentation yourself.

For OpenClaw, start from the repository clone step in the upstream docs:

- [OpenClaw install overview](https://docs.openclaw.ai/install)
- [OpenClaw Docker guide](https://docs.openclaw.ai/install/docker)
- [OpenClaw Hetzner guide](https://docs.openclaw.ai/install/hetzner)

That separation keeps this repository focused on infrastructure only and avoids baking workload decisions into Terraform or cloud-init.
