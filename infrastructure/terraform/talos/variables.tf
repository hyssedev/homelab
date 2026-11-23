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
}

variable "talos_image_factory_id" {
  description = "Talos Image Factory ID."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version."
  type        = string
}

variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "nodes" {
  description = "List of nodes and their configurations."
  type = list(object({
    hostname = string
    ip       = string
    cores    = number
    memory   = number
    role     = string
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
