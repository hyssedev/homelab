terraform {
  required_providers {
    flux = {
      source  = "fluxcd/flux"
      version = "1.10.2"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "3.6.0"
    }
  }
}

provider "flux" {
  kubernetes = {
    config_path = var.kubeconfig_path
  }

  git = {
    url    = var.repository_url
    branch = var.branch

    ssh = {
      username    = "git"
      private_key = file(pathexpand("~/.ssh/flux_deploy_key"))
    }
  }
}

provider "kubernetes" {
  config_path = var.kubeconfig_path
}
