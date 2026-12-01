# kubelab

A kubernetes homelab, managed through GitOps (Flux).

The whole point is rebuildability. Hardware changes often, right now it's an
i7-4770 with 32GB of RAM, sometimes it's a dedicated server — so nothing here is tied to a
specific machine. I want to be able to go from a fresh box to a working cluster
in a few minutes.

## Layout

```
.
├── clusters/
│   └── homelab/          # what Flux applies; the source of truth
│       ├── flux-system/
│       ├── infrastructure/
│       └── apps/
├── infrastructure/
│   └── terraform/
│       ├── talos/        # provisions the VMs and installs the OS
│       ├── cilium/       # brings the nodes up before Flux takes over
│       └── flux/         # bootstraps Flux
└── .github/
    └── renovate.json
```

## Bootstrapping

Terraform does the initial bring-up, then steps aside. Once Flux is installed,
everything after that is just commits to this repo — the cluster is never
touched by hand again.

Apply the modules in order:

```sh
# 1. nodes + OS
cd infrastructure/terraform/talos && terraform init && terraform apply

# 2. networking, so the nodes become ready
cd ../cilium && terraform init && terraform apply

# 3. Flux
cd ../flux && terraform init && terraform apply

# 4. hand networking over to Flux
cd ../cilium && terraform state rm helm_release.cilium
```

That last step is what makes Flux own networking from then on, same as
everything else.