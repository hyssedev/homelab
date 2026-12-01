resource "helm_release" "cilium" {
  name       = "cilium"
  repository = "https://helm.cilium.io/"
  chart      = "cilium"
  namespace  = "kube-system"

  version = var.cilium_version

  values = [
    file("${path.module}/../../../clusters/homelab/infrastructure/cilium/app/values.yaml")
  ]

  wait            = true
  timeout         = 600
  cleanup_on_fail = true
  atomic          = true
}
