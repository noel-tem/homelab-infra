locals {
  # false shuts the container down (and keeps it down across host reboots); data is kept
  pihole_running = true
  # Set with running in ansible/group_vars/all.yml, which the playbook reads too
  pihole2_running = try(local.guests.pihole2.running, true)
}

module "pihole" {
  source = "../../modules/lxc"

  name             = "pi-hole"
  vm_id            = local.guests.pihole.vmid
  started          = local.pihole_running
  start_on_boot    = local.pihole_running
  node_name        = local.guests.pihole.node
  template_file_id = local.debian_template[local.guests.pihole.node]
  ipv4_address     = "${local.guests.pihole.ip}/${local.guest_prefixes.pihole}"
  ipv4_gateway     = local.guest_gateways.pihole
  vlan_id          = local.guest_networks.pihole.vlan_id
  # The host's resolv.conf points at Tailscale's resolver, which containers can't reach
  dns_servers = local.pihole_ips
  disk_size   = 8
  firewall    = true
}

# The second Pi-hole, on live-laugh-nicolekidman; no HA, since the point is that it's already up when the first isn't
module "pihole2" {
  source = "../../modules/lxc"

  name             = "pi-hole2"
  vm_id            = local.guests.pihole2.vmid
  started          = local.pihole2_running
  start_on_boot    = local.pihole2_running
  node_name        = local.guests.pihole2.node
  template_file_id = local.debian_template[local.guests.pihole2.node]
  ipv4_address     = "${local.guests.pihole2.ip}/${local.guest_prefixes.pihole2}"
  ipv4_gateway     = local.guest_gateways.pihole2
  vlan_id          = local.guest_networks.pihole2.vlan_id
  # The host's resolv.conf points at Tailscale's resolver, which containers can't reach
  dns_servers = local.pihole_ips
  disk_size   = 8
  # nicolekidman has no local-lvm, only ZFS
  datastore_id = "local-zfs"
  firewall     = true
}
