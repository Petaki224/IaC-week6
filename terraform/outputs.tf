locals {
  proxmox_ips = {
    for name, vm in proxmox_virtual_environment_vm.vm :
    name => try([for ip in flatten(vm.ipv4_addresses) : ip if ip != "127.0.0.1"][0], "unknown")
  }
  azure_ips = { for name, pip in azurerm_public_ip.pip : name => pip.ip_address }
}

# inventory voor ansible, de pipeline zet dit in ansible/inventory.ini
output "inventory" {
  value = templatefile("${path.module}/inventory.tftpl", {
    proxmox = local.proxmox_ips
    azure   = local.azure_ips
  })
}
