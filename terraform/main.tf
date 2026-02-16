terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc07"
    }
  }
}

provider "proxmox" {
  pm_api_url      = var.pm_api_url
  pm_user         = var.pm_user
  pm_password     = var.pm_password
  pm_tls_insecure = true
}

resource "proxmox_vm_qemu" "vms" {
  for_each = var.vms

  # ===== IDENTIFICATION =====
  name        = each.key
  vmid        = each.value.vmid
  target_node = var.target_node

  # ===== CLONAGE =====
  clone      = var.template_name
  full_clone = true

  # ===== BOOT & SYSTEME =====
  boot    = "order=scsi0"
  scsihw  = "virtio-scsi-pci"
  os_type = "cloud-init"
  agent   = 1

  serial {
    id = 0
  }

  # ===== CPU & MEMOIRE =====
  cpu {
    cores   = each.value.cores
    sockets = 1
  }

  memory = each.value.memory

  # ===== STOCKAGE =====
  disks {
    scsi {
      scsi0 {
        disk {
          size    = each.value.disk_size
          storage = var.storage_pool
        }
      }
    }
    ide {
      ide2 {
        cloudinit {
          storage = var.storage_pool
        }
      }
    }
  }

  # ===== RESEAU =====
  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"
  }

  # ===== CLOUD-INIT =====
  ciuser     = var.ciuser
  cipassword = var.cipassword
  sshkeys    = var.sshkey
  ipconfig0  = "ip=dhcp"
}



# (Optionnel) Affiche l'adresse IP de la VM si elle est disponible
output "vm_ips" {
  value = { for k, v in proxmox_vm_qemu.vms : k => v.default_ipv4_address }
}

output "ansible_inventory" {
  value = templatefile("inventory.tpl", { 
    hosts = { 
      for k, v in var.vms : k => {
        "name" = k
        "type" = v.type
        "ip_addr" = proxmox_vm_qemu.vms[k].default_ipv4_address
      }
    }
    user = var.ciuser
  })
  sensitive = true
}

resource "local_file" "ansible_inventory" {
  content = templatefile("inventory.tpl", { 
    hosts = { 
      for k, v in var.vms : k => {
        "name" = k
        "type" = v.type
        "ip_addr" = proxmox_vm_qemu.vms[k].default_ipv4_address
      }
    }
    user = var.ciuser
  })
  filename  = "../ansible/inventory.ini"
}

output "gitlab_ip" {
  value = proxmox_vm_qemu.vms[var.gitlab_hostname].default_ipv4_address
  sensitive = false
}