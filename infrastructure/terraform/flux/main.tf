resource "flux_bootstrap_git" "this" {
  path = "clusters/homelab"
}

resource "kubernetes_secret_v1" "sops_age" {
  metadata {
    name      = "sops-age"
    namespace = "flux-system"
  }

  data = {
    "age.agekey" = base64encode(file(pathexpand(var.sops_age_key_path)))
  }

  depends_on = [flux_bootstrap_git.this]
}
