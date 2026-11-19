variable "username" {
  type = string
}
variable "password" {
  type      = string
  sensitive = true
}

variable "endpoint" {
  type = string
}

variable "node_name" {
  type = string
}

variable "talos_version" {
  type = string
}

variable "talos_image_factory_id" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "cluster_name" {
  type = string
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
