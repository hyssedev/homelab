resource "terraform_data" "gateway_api_crds" {
  input = filesha256("${path.module}/../../../clusters/homelab/infrastructure/gateway/app/kustomization.yaml")

  provisioner "local-exec" {
    command = "kubectl --kubeconfig ${pathexpand(var.kubeconfig_path)} apply --server-side -k ${path.module}/../../../clusters/homelab/infrastructure/gateway/app"
  }
}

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

  depends_on = [terraform_data.gateway_api_crds]
}
