# Troubleshooting

## Terraform Cannot Read The SSH Public Key

- If you use `ssh_public_key`, make sure the value is the full public key line.
- If you use `ssh_public_key_path`, make sure the path is readable inside the Terraform container.
- When using a local key file, run Terraform commands with a Docker-shared directory:

  ```bash
  HOST_SSH_DIR=$HOME/.ssh make terraform-plan
  ```

- Then point Terraform at the mounted path:

  ```hcl
  ssh_public_key_path = "/host-ssh/id_ed25519.pub"
  ```

## SSH To The VM Fails

- Confirm the server IP with `make ip`.
- Confirm the firewall allows your source IP inside `ssh_allowed_cidrs`.
- Verify you are using the private key that matches the public key registered through Terraform.
- If needed, force the key explicitly:

  ```bash
  make ssh SSH_ARGS='-i ~/.ssh/id_ed25519_hetzner'
  ```

## Docker Is Missing After Provisioning

- SSH into the VM and check:

  ```bash
  docker --version
  docker compose version
  test -f /var/lib/bootstrap-complete && echo "bootstrap marker ok"
  ```

- If the bootstrap marker is missing, inspect cloud-init logs:

  ```bash
  sudo cloud-init status
  sudo journalctl -u cloud-init -u cloud-final --no-pager
  ```

## `deploy` Cannot Run Docker

- Check group membership:

  ```bash
  id
  ```

- If `docker` is not listed, log out and back in so the new group membership takes effect.
- As a temporary fallback, use `sudo docker ...` while you verify bootstrap completed successfully.

## Disk Is Full

- Check disk usage:

  ```bash
  df -h
  du -sh /var/lib/docker/*
  ```

- Remove old images carefully with `docker image prune`.
- Resize the server if your later workload grows beyond the original plan.
