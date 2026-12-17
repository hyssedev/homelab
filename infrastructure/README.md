<div align="center">

<img src="https://raw.githubusercontent.com/cncf/artwork/main/projects/kubernetes/icon/color/kubernetes-icon-color.png" align="center" width="144px" height="144px"/>

_... bootstrapped with Terraform, then handed over to Flux_ 🤖

</div>

---

## Overview

This is everything needed to go from a bare Proxmox host to a cluster running Flux. Terraform does the initial bring-up, then steps aside, and from then on the cluster is only ever changed by commits to this repo.

The modules live in `infrastructure/terraform` and are applied in order, each with its own local state:

| Module   | What it does                                                                                               |
| -------- | ---------------------------------------------------------------------------------------------------------- |
| `talos`  | Creates the Proxmox VMs, installs Talos and bootstraps Kubernetes. Outputs the kubeconfig and talosconfig. |
| `cilium` | Installs the Gateway API CRDs and Cilium, so the nodes become ready.                                       |
| `flux`   | Bootstraps Flux against this repo and creates the SOPS age secret.                                         |

## Requirements

- A working Proxmox installation.
- `terraform` and `kubectl`.
- The SOPS age private key.

## Cluster Bringup

1. `cd infrastructure/terraform/talos && terraform init && terraform apply`
   - Creates the Talos VMs based on the variables in `variables.tf` and the locals in `locals.tf`, e.g. the machine config patches.
   - Downloads the Talos image from the specified image factory ID, applies the control-plane and worker configs and pretty much gets them up.
   - Flannel and kube-proxy are disabled, the control planes stay schedulable, and they share a Layer 2 VIP which is also the cluster endpoint.
   - Returns both the kubeconfig and the talosconfig:
     - `terraform output -raw kubeconfig > ~/.kube/config`
     - `terraform output -raw talosconfig > ~/.talos/config`
2. `cd infrastructure/terraform/cilium && terraform init && terraform apply`
   - Installs the Gateway API CRDs from `clusters/homelab/infrastructure/gateway/app` and then Cilium as CNI, as a replacement for the Talos default CNI Flannel.
   - It uses the same values file as Flux, so there is no drift on handover.
   - This is required to get the cluster in a healthy state.
3. `cd infrastructure/terraform/flux && terraform init && terraform apply`
   - Bootstraps Flux and adds the `sops-age` secret, needed for secrets management.
4. `cd infrastructure/terraform/cilium && terraform state rm helm_release.cilium`
   - Given that Cilium is initially installed through Terraform to get the initial healthy cluster state, its state has to be removed after installing Flux, in order to leave ownership of Cilium to Flux itself.

After running these commands, the cluster should be up-and-running and Flux reconciliation should begin.

## Upgrading Talos

Upgrade one node at a time, using the `factory.talos.dev/nocloud-installer/<id>:v<version>` image and not the plain installer.

## External Access

Nothing is exposed publicly. Tailscale gives admin/private access from outside the network.

## Secrets

Secrets are SOPS-encrypted in git. To encrypt a new or changed secret, run `sops --encrypt --in-place <file>.yaml` from the repo root (the `.sops.yaml` there holds the age public key and the field regexes). Flux decrypts Kubernetes secrets at apply time using the `sops-age` secret in `flux-system`.
