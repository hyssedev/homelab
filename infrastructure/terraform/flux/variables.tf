variable "kubeconfig_path" {
  description = "Path to kubeconfig."
  type        = string
  default     = "~/.kube/config"
}

variable "repository_url" {
  description = "Git repository URL."
  type        = string
  default     = "ssh://git@github.com/hyssedev/homelab.git"
}

variable "branch" {
  description = "Git branch name."
  type        = string
  default     = "main"
}

variable "sops_age_key_path" {
  description = "Path to the SOPS age private key file."
  type        = string
  default     = "~/Library/Application Support/sops/age/keys.txt"
}
