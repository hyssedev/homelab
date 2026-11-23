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
  install_image = "factory.talos.dev/installer/${var.talos_image_factory_id}:v${var.talos_version}"

  # All nodes wide config, disables default CNI and kube-proxy, enables kubePrism
  install_config_patch = yamlencode({
    machine = {
      install = {
        disk  = "/dev/vda"
        image = local.install_image
      }

      features = {
        kubePrism = {
          enabled = true
          port    = 7445
        }
      }
    }

    cluster = {
      network = {
        cni = {
          name = "none"
        }
      }

      proxy = {
        disabled = true
      }
    }
  })

  # Control plane config, allow scheduling on control planes
  controlplane_config_patch = yamlencode({
    cluster = {
      allowSchedulingOnControlPlanes = true
    }
  })
}
