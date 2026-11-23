provider "helm" {
  kubernetes = {
    config_path = pathexpand("~/.kube/config")
  }
}