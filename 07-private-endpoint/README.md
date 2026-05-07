# Episode 07 — Private Networking

Deploy a Container App with **public network access disabled** and reach it through a **Private Endpoint** from inside an Azure VNet. We'll provision a VNet, drop a Linux jump host in the same VNet (with a tightly-scoped NSG), wire a Private Endpoint to the ACA environment, and demonstrate accessing the app **only** from within the network.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 06 — Custom Domains](../06-custom-domain) · **Next:** [Episode 08 — KEDA + MySQL](../08-keda-mysql)

---

## What you'll learn

- How to disable public network access on an ACA environment using `azapi_resource_action`.
- How to create a **Private Endpoint** with the `managedEnvironments` subresource.
- How `private_endpoint_network_policies = "Disabled"` is required on the PE subnet.
- How to drive an NSG inbound rule from a `var.allowed_admin_cidrs` allow-list.
- How to use `/etc/hosts` on the jump host to route the app FQDN to the PE's private IP.

## Architecture

```mermaid
flowchart TB
  USER([You])
  subgraph RG["Resource Group: ACA-PE-RG"]
    subgraph VNET["VNet 10.0.0.0/16"]
      VM["Linux VM jump host<br/>10.0.0.0/24<br/>NSG: SSH only from allowed_admin_cidrs"]
      PE["Private Endpoint<br/>10.0.1.0/24<br/>private IP for ACA"]
    end
    ENV["ACA Environment<br/>(public access disabled)"]
    APP[Container App<br/>default-app]
    PE -.connects to.-> ENV
    ENV --> APP
  end
  USER -->|SSH 22| VM
  VM -->|"curl <fqdn>"| PE
```

## 💰 Cost & cleanup

This episode runs a **`Standard_D2_v3` VM** + dedicated workload-profile capacity + Private Endpoint — expect a few US$ per day while up. **`terraform destroy` as soon as you finish testing.**

## Prerequisites

- Root [prerequisites](../README.md#prerequisites-do-this-once).
- Your current public IP for the SSH allow-list: `curl -s ifconfig.me` → use as `<ip>/32`.
- A strong VM admin password.

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Pins `azurerm`, `random`, **and `azapi`** (used to disable public access). |
| [variables.tf](variables.tf) | Inputs incl. `vm_admin_password` (sensitive, required) and `allowed_admin_cidrs`. |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace. |
| [virtual-network.tf](virtual-network.tf) | VNet + two subnets (workload + PE), the Private Endpoint to the ACA env, and the `azapi_resource_action` that turns off public access. |
| [virtual-machine.tf](virtual-machine.tf) | NIC, public IP, NSG (one Allow rule per CIDR in `allowed_admin_cidrs`), Linux VM. |
| [container-app.tf](container-app.tf) | Workload-profile env + Container App. |
| [outputs.tf](outputs.tf) | `vm_public_ip`, `ssh_command`, `etc_hosts_line`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-PE-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-PE-ENV` | ACA environment. |
| `log_analytics_workspace_name` | `string` | `ACA-PE-LOG` | Log Analytics workspace. |
| `virtual_network_name` | `string` | `ACA-VNET` | VNet name. |
| `subnet_name` | `string` | `ACA-SUBNET` | Workload subnet. |
| `vnet_address_space` | `string` | `10.0.0.0/16` | VNet CIDR. |
| `subnet_address_prefix` | `string` | `10.0.0.0/24` | Workload subnet CIDR. |
| `vm_admin_password` | `string` | — *(required, sensitive)* | Jump-host VM admin password. |
| `allowed_admin_cidrs` | `list(string)` | `[]` | CIDRs allowed inbound SSH on the NSG. |

## Setup & deploy

```bash
cd 07-private-endpoint
cp terraform.tfvars.example terraform.tfvars
# edit vm_admin_password and allowed_admin_cidrs
terraform init
terraform apply
```

## Verification

1. SSH to the jump host:
   ```bash
   $(terraform output -raw ssh_command)
   ```
2. On the VM, append the `/etc/hosts` line so the FQDN resolves to the PE's private IP:
   ```bash
   echo "$(terraform output -raw etc_hosts_line)" | sudo tee -a /etc/hosts
   ```
3. Try the app:
   ```bash
   FQDN=$(echo "$(terraform output -raw etc_hosts_line)" | awk '{print $2}')
   curl -ki "https://$FQDN"
   # → 200 OK from inside the VNet
   ```
4. Try the same `curl` from your laptop — it must fail (DNS won't resolve, or you'll get a closed connection). That's the point.

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **Drop password auth.** Switch [virtual-machine.tf](virtual-machine.tf) to `disable_password_authentication = true` and provide an `admin_ssh_key` block.
- **Add a Private DNS Zone.** Instead of editing `/etc/hosts`, create an `azurerm_private_dns_zone` for `*.azurecontainerapps.io` and link it to the VNet. Then DNS resolution "just works" for any VM in the network.
- **Attach Bastion.** Replace the public IP + NSG with Azure Bastion for portal-based RDP/SSH without exposing port 22.

## What's next

➡️ [Episode 08 — KEDA + MySQL](../08-keda-mysql): event-driven autoscaling against a MySQL-backed app.
