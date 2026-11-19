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
}
