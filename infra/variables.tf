variable "hcloud_token" {
  description = "Hetzner Cloud API token."
  type        = string
  sensitive   = true
}

variable "ssh_public_key" {
  description = "Inline SSH public key content. Set this or ssh_public_key_path."
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_public_key_path" {
  description = "Path to an SSH public key file. Set this or ssh_public_key."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = (
      (var.ssh_public_key_path == null ? "" : trimspace(var.ssh_public_key_path)) == "" ||
      can(file(var.ssh_public_key_path))
    )
    error_message = "ssh_public_key_path must point to a readable public key file."
  }
}

variable "server_name" {
  description = "Name for the Hetzner Cloud server."
  type        = string
  default     = "docker-host-01"
}

variable "server_type" {
  description = "Hetzner server type."
  type        = string
  default     = "cpx22"
}

variable "server_location" {
  description = "Hetzner location, such as fsn1, nbg1, hel1, ash, or hil."
  type        = string
  default     = "nbg1"
}

variable "server_image" {
  description = "Server image slug."
  type        = string
  default     = "debian-12"
}

variable "enable_server_backups" {
  description = "Whether Hetzner VM backups are enabled."
  type        = bool
  default     = false
}

variable "enable_delete_protection" {
  description = "Whether Hetzner delete protection is enabled."
  type        = bool
  default     = true
}

variable "ssh_allowed_cidrs" {
  description = "CIDR ranges allowed to access SSH. Defaults to open SSH from anywhere if omitted."
  type        = list(string)
  default     = ["0.0.0.0/0", "::/0"]
}

variable "timezone" {
  description = "Server timezone configured during bootstrap."
  type        = string
  default     = "UTC"
}

variable "labels" {
  description = "Labels applied to Hetzner resources."
  type        = map(string)
  default = {
    managed_by = "terraform"
    project    = "cloud-vm-setup"
  }
}
