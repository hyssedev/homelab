locals {
  # Node groups
  controlplane_nodes = {
    for node in var.nodes : node.hostname => node
    if node.role == "controlplane"
  }

  worker_nodes = {
    for node in var.nodes : node.hostname => node
    if node.role == "worker"
  }

  # Node networking
  node_ips                = [for node in var.nodes : node.ip]
  controlplane_ips        = [for node in values(local.controlplane_nodes) : node.ip]
  primary_control_node_ip = local.controlplane_ips[0]
  cluster_endpoint        = "https://${local.primary_control_node_ip}:6443"

  # Talos installation
  install_image = "factory.talos.dev/nocloud-installer/${var.talos_image_factory_id}:v${var.talos_version}"

  # All nodes wide config, Talos 1.14 multi-document format: install disk and a user volume for local-path storage on the data disk
  install_config_patch = join("---\n", [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UnattendedInstallConfig"
      installer = {
        image = local.install_image
      }
      provisioning = {
        diskSelector = {
          match = "disk.dev_path == \"/dev/vda\""
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UserVolumeConfig"
      name       = "local-path-provisioner"
      provisioning = {
        diskSelector = {
          match = "!system_disk"
        }
        minSize = "10GiB"
      }
    }),
  ])

  # Control plane config, disables default CNI and kube-proxy, allows scheduling on control planes
  controlplane_config_patch = join("---\n", [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeFlannelCNIConfig"
      "$patch"   = "delete"
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeProxyConfig"
      enabled    = false
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeNodeConfig"
      taints = {
        "node-role.kubernetes.io/control-plane" = {
          "$patch" = "delete"
        }
      }
    }),
  ])
}
