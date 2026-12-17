<div align="center">

<img src="https://raw.githubusercontent.com/cncf/artwork/main/projects/kubernetes/icon/color/kubernetes-icon-color.png" align="center" width="144px" height="144px"/>

_... managed with Flux, Renovate and GitHub_ 🤖

</div>

<div align="center">

[![Talos](https://img.shields.io/badge/Talos-Linux-FF7300?style=flat-square)](https://talos.dev)&nbsp;
[![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://kubernetes.io)&nbsp;
[![Flux](https://img.shields.io/badge/Flux-5468FF?style=flat-square&logo=flux&logoColor=white)](https://fluxcd.io)&nbsp;
[![Renovate](https://img.shields.io/badge/Renovate-1A1F6C?style=flat-square&logo=renovate&logoColor=white)](https://github.com/renovatebot/renovate)

</div>

---

## Overview

This is my mono repo for my home infrastructure, a Kubernetes homelab managed through GitOps.

It follows the concept of Infrastructure as Code and, by using [Terraform](https://www.terraform.io), [Flux](https://github.com/fluxcd/flux2) and [Renovate](https://github.com/renovatebot/renovate), creates a reproducible, mostly self-managing implementation.

The whole point is rebuildability. Hardware changes often, so nothing here is tied to a specific machine. I want to go from a fresh box to a working cluster in a few minutes. Terraform does the initial bring-up and then steps aside, and from then on the cluster is only ever changed by commits to this repo.

At the bottom of this page is the bringup process that I follow for this cluster. I recommend reading top-to-bottom to understand the cluster structure, which will help understand what's needed for the bringup.

---

## Hardware

My HomeLab is a single Proxmox host, and the whole cluster runs as VMs on it. Right now that is an i7-4770 with 32GB of RAM, but sometimes it's a dedicated server instead.

| Device                         | Count | OS Disk Size | Data Disk Size | RAM  | CPU     | Operating System |
| ------------------------------ | ----- | ------------ | -------------- | ---- | ------- | ---------------- |
| Proxmox host (i7-4770, 32GB)   | 1     |              |                | 32GB | 4c/8t   | Proxmox VE       |
| Talos VM (control-plane nodes) | 3     | 20GB         | 50GB           | 4GB  | 2 cores | Talos            |
| Talos VM (worker nodes)        | 3     | 20GB         | 100GB          | 5GB  | 3 cores | Talos            |

The VM sizes come from `infrastructure/terraform/talos/variables.auto.tfvars` and change whenever the hardware does. The control planes are schedulable, so they run workloads as well.

## Kubernetes

The cluster is based on [Talos](https://www.talos.dev) with 3 control-plane nodes and 3 worker nodes. The control planes share a Layer 2 VIP that serves as the Kubernetes API endpoint.

### Core Components

- [cilium/cilium](https://github.com/cilium/cilium): CNI and kube-proxy replacement, with L2 announcements and LB IPAM, Gateway API for ingress, and Hubble.
- [jetstack/cert-manager](https://cert-manager.io/docs/): Creates SSL certificates for services in my Kubernetes cluster.
- [rancher/local-path-provisioner](https://github.com/rancher/local-path-provisioner): Persistent storage on a dedicated data disk per node.
- [prometheus-community/kube-prometheus-stack](https://github.com/prometheus-community/helm-charts): Prometheus and Grafana for monitoring.
- [kubernetes-sigs/metrics-server](https://github.com/kubernetes-sigs/metrics-server): Resource metrics for `kubectl top` and autoscaling.
- [getsops/sops](https://github.com/getsops/sops): Encrypts secrets with age so they can live in git.
- [Flux notifications](https://fluxcd.io/flux/monitoring/alerts/): Reports each reconcile back to GitHub as a commit status.

### Apps

- [Pi-hole](https://pi-hole.net): DNS and ad blocking.
- [Bifrost](https://github.com/maximhq/bifrost): LLM gateway.
- [dynacat](https://github.com/Panonim/dynacat): Dashboard.
- [Tailscale](https://tailscale.com): Private access from outside the network.

### GitOps

[Flux](https://github.com/fluxcd/flux2) watches my [homelab cluster](./clusters/homelab) folder (see Repository Structure below) and makes the changes to my cluster based on the YAML manifests.

[Renovate](https://github.com/renovatebot/renovate) watches my **entire** repository looking for dependency updates. When they are found, a PR is automatically created. When PRs are merged, [Flux](https://github.com/fluxcd/flux2) applies the changes to my cluster.

Charts and images are tagged in the various YAML files to enable Renovate to watch and update them as needed.

## Network Configuration

The gateway has its own IP, handed out by Cilium LB IPAM and announced over L2. A dnsmasq wildcard resolves my internal domain to it, so a new service only needs an HTTPRoute and a hostname, with no DNS changes.

The Proxmox host, the Talos nodes, the API VIP and the gateway are all on the same network. Remote access goes through Tailscale. Certificates are managed through Cloudflare using cert-manager and the DNS01 challenge.

## Repository Structure

The repository directories are:

- **.github**: GitHub support files and renovate configuration.
- **clusters**: The cluster itself.
  - **homelab**: The homelab cluster.
    - **flux-system**: Flux itself, generated by the bootstrap. Don't edit.
    - **infrastructure**: Components the apps depend on: cilium, gateway, cert-manager, local-path-provisioner, metrics-server and notifications.
    - **apps**: The applications to load, one directory each.
- **infrastructure**: Everything needed to go from nothing to a cluster running Flux.
  - **terraform**: The `talos`, `cilium` and `flux` modules. See [infrastructure](./infrastructure/README.md).

Every app and infrastructure component has the same shape: a `ks.yaml` (the Flux Kustomization) and an `app/` directory with the manifests. Helm-based ones add a `helmrelease.yaml` and a `helmrepository.yaml`. Resources that need CRDs from the same chart go in a separate `config/` directory with its own `config-ks.yaml`.

## Cluster Configuration

### Application Secrets

Application secrets are encrypted with [SOPS](https://github.com/getsops/sops) and age, and committed to git. The `.sops.yaml` in the root holds the age public key and the fields to encrypt. Flux decrypts them at apply time using the `sops-age` secret in `flux-system`, which Terraform creates during the bootstrap. Name encrypted files `secret.yaml` or `*-secret.yaml`: pre-commit leaves those alone but still checks they are encrypted.

## Persistent Volume Management

Persistent volumes are stored with local-path-provisioner. Each node has a second disk that Talos formats as a user volume, and volumes are carved out of it. This means data lives on the node it was created on and is not replicated.

Apps without persistence lose any state set through their UI when they restart, so durable configuration belongs in git.

## Installation

The initial bootstrap requires a working Proxmox installation, the `terraform` and `kubectl` tools, and the SOPS age private key.

### Cluster Bringup

The initial bootstrap of the cluster is done by applying the three Terraform modules in order. See [infrastructure](./infrastructure/README.md) for the full details.

```shell
cd infrastructure/terraform/talos && terraform init && terraform apply
cd ../cilium && terraform init && terraform apply
cd ../flux && terraform init && terraform apply
cd ../cilium && terraform state rm helm_release.cilium
```

The last step is what makes Flux own networking from then on, same as everything else.

### Adding a New Package / Updating Configuration

Adding a new package is simply done by following the patterns of an existing, similar package, registering it in `clusters/homelab/apps/kustomization.yaml`, and pushing the commit to GitHub. Flux will then notice the change and apply it.

### Ongoing Maintenance

Maintenance of the cluster is fairly minimal.

- Renovate creates PRs to update helm charts, flux system files, or docker images in the cluster.
- Flux applies any merged PRs or changes to the repo to the cluster automatically.

To check on things:

```shell
flux get kustomizations
flux get helmreleases -A
flux reconcile kustomization <name> --with-source
```
