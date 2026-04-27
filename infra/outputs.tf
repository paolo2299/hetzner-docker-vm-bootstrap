output "server_name" {
  description = "Name of the Hetzner Cloud server."
  value       = hcloud_server.host.name
}

output "server_ipv4" {
  description = "Public IPv4 address of the server."
  value       = hcloud_server.host.ipv4_address
}

output "server_ipv6" {
  description = "Public IPv6 address of the server, if enabled."
  value       = hcloud_server.host.ipv6_address
}

output "ssh_command" {
  description = "Example SSH command for the deploy user."
  value       = "ssh ${local.bootstrap_user}@${hcloud_server.host.ipv4_address}"
}
