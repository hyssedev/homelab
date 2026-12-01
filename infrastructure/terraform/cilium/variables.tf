variable "cilium_version" {
  description = "Cilium version."
  type        = string
  default     = "1.20.5"
}

variable "kubeconfig_path" {
  description = "Path to kubeconfig."
  type        = string
  default     = "~/.kube/config"
}
