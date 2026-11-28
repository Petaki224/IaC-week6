# 2 vm's op proxmox (wp-1 en wp-2)

resource "proxmox_download_file" "ubuntu" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = var.node_name
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-cloudimg-week6.img"
}

resource "proxmox_virtual_environment_file" "user_data" {
  for_each     = toset(var.proxmox_vms)
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.node_name

  source_raw {
    file_name = "${each.key}-user-data.yaml"
    data = templatefile("${path.module}/cloud-init/proxmox.yaml.tftpl", {
      hostname       = each.key
      username       = var.vm_user
      ssh_public_key = trimspace(file(pathexpand(var.proxmox_ssh_public_key_file)))
      packages       = []
    })
  }
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each  = toset(var.proxmox_vms)
  name      = each.key
  node_name = var.node_name
  tags      = ["iac", "week6"]

  agent {
    enabled = true
  }

  cpu {
    cores = 1
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = 2048
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = proxmox_download_file.ubuntu.id
    interface    = "virtio0"
    size         = 10
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    datastore_id      = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data[each.key].id

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  operating_system {
    type = "l26"
  }

  serial_device {}
}
