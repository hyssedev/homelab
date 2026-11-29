resource "flux_bootstrap_git" "this" {
  path = "clusters/homelab"

  embedded_manifests = true
}
