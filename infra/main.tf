locals {
  resolved_ssh_public_key = trimspace(coalesce(var.ssh_public_key, try(file(var.ssh_public_key_path), "")))
  bootstrap_user          = "deploy"
  common_labels = merge(var.labels, {
    role = "docker-host"
  })
}

check "ssh_public_key_source" {
  assert {
    condition = (
      (var.ssh_public_key == null ? "" : trimspace(var.ssh_public_key)) != "" ||
      (var.ssh_public_key_path == null ? "" : trimspace(var.ssh_public_key_path)) != ""
    )
    error_message = "Provide either ssh_public_key or ssh_public_key_path."
  }
}

resource "hcloud_ssh_key" "deploy" {
  name       = "${var.server_name}-deploy"
  public_key = local.resolved_ssh_public_key
  labels     = local.common_labels
}

resource "hcloud_server" "host" {
  name               = var.server_name
  server_type        = var.server_type
  location           = var.server_location
  image              = var.server_image
  ssh_keys           = [hcloud_ssh_key.deploy.id]
  labels             = local.common_labels
  backups            = var.enable_server_backups
  delete_protection  = var.enable_delete_protection
  rebuild_protection = var.enable_delete_protection

  user_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    timezone       = var.timezone
    deploy_user    = local.bootstrap_user
    ssh_public_key = local.resolved_ssh_public_key
    server_name    = var.server_name
  })

  lifecycle {
    # cloud-init only runs on first boot; changing this later should not
    # trigger an unexpected server replacement during routine applies.
    ignore_changes = [user_data]
  }
}

resource "hcloud_firewall" "edge" {
  name   = "${var.server_name}-edge"
  labels = local.common_labels

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = var.ssh_allowed_cidrs
  }

  apply_to {
    server = hcloud_server.host.id
  }
}
