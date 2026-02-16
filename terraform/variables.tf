variable "vms" {
    description     = "Map for the VM to deploy"
    type            = map(object({
        vmid        = number
        cores       = number
        memory      = number
        disk_size   = number
        type        = string
    }))
    default = {}
}

# VM BASICS INFOS
variable "target_node" {
    description = "Node ProxMox where to deploy"
    type        = string
    default     = "pve"
}

variable "template_name" {
    description = "Name of VM Template to use"
    type        = string
    default     = "tpl-ubuntu2404"
}

variable "storage_pool" {
    description = "The pool proxmox to use for storage"
    type        = string
    default     = "local-lvm"
}

variable "ciuser" {
    description = "User for cloud-init"
    type        = string
    default     = "root"
}

variable "cipassword" {
    description = "Password for cloud-init"
    type        = string
    sensitive   = true
    default     = null
}

variable "sshkey" {
    description = "SSH PubKey for cloud-init"
    type        = string
    default     = null
}


# AUTH INFOS
variable "pm_api_url" {
    description = "API URL of ProxMox"
    type        = string
}

variable "pm_user" {
    description = "ProxMox User"
    type        = string
    default     = "terraform@pve"
}

variable "pm_password" {
    description = "ProxMox Password"
    type        = string
    sensitive   = true
    default     = null
}

# SCRIPT INFOS
variable "gitlab_hostname" {
    description = "Gitlab hostname"
    type        = string
    default     = null
}