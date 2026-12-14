variable "username" {
  description = "Username for Proxmox login."
  type        = string
}
variable "password" {
  description = "Password for Proxmox login."
  type        = string
  sensitive   = true
}

variable "endpoint" {
  description = "Promxox VE endpoint."
  type        = string
}

variable "node_name" {
  description = "Node name to install Talos VMs on."
  type        = string
}

variable "talos_version" {
  description = "Talos version to use."
  type        = string
  default     = "1.14.8"
}

variable "talos_image_factory_id" {
  description = "Talos Image Factory ID."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version."
  type        = string
  default     = "1.37.4"
}

variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "controlplane_vip" {
  description = "Shared VIP for the Kubernetes API."
  type        = string
}

variable "nodes" {
  description = "List of nodes and their configurations."
  type = list(object({
    hostname       = string
    ip             = string
    cores          = number
    memory         = number
    role           = string
    data_disk_size = optional(number)
  }))

  validation {
    condition = alltrue([
      for node in var.nodes :
      contains(["controlplane", "worker"], node.role)
    ])
    error_message = "Node role must be either controlplane or worker."
  }

  validation {
    condition = length([
      for node in var.nodes : node
      if node.role == "controlplane"
    ]) >= 1
    error_message = "At least one control-plane node is required."
  }

  validation {
    condition = length(distinct([
      for node in var.nodes : node.hostname
    ])) == length(var.nodes)
    error_message = "Node hostnames must be unique."
  }

  validation {
    condition = length(distinct([
      for node in var.nodes : node.ip
    ])) == length(var.nodes)
    error_message = "Node IP addresses must be unique."
  }
}

variable "iso_datastore_id" {
  description = "Datastore for the downloaded Talos image."
  default     = "local"
  type        = string
}

variable "vm_datastore_id" {
  description = "Datastore for the VM disks."
  default     = "tank"
  type        = string
}

variable "init_datastore_id" {
  description = "Datastore for VM cloud-init config."
  default     = "local-lvm"
  type        = string
}

variable "network_bridge" {
  description = "Proxmox bridge the VMs attach to."
  default     = "vmbr0"
  type        = string
}

variable "gateway" {
  description = "Default gateway for VM networking."
  default     = "192.168.1.1"
  type        = string
}

variable "subnet_mask" {
  description = "CIDR prefix length (24 for /24)."
  default     = "24"
  type        = string
}

variable "data_disk_size" {
  description = "Default size in GB of the second disk on each node, used for local-path storage. Overridden per node by nodes[].data_disk_size."
  default     = 30
  type        = number
}
