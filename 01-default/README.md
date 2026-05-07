# Episode 01 — Hello ACA

Your first Azure Container App. We provision a resource group, a Log Analytics workspace, an ACA environment, and a single container that serves HTTP traffic on the public internet. This is the baseline every other episode in the series builds on.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Next:** [Episode 02 — Workload Profiles](../02-workload-profile)

---

## What you'll learn

- The minimum set of Azure resources needed to run a container with public ingress.
- How a Log Analytics workspace plugs into a Container App environment.
- How to expose a container on HTTPS without managing certificates yourself.
- How to use a System-Assigned managed identity (we'll use it for real in later episodes).
- How to verify the deployment with a single `terraform output` + `curl`.

## Architecture

```mermaid
flowchart TB
  subgraph RG["Resource Group: ACA-RG"]
    LAW[Log Analytics Workspace<br/>ACA-LOG]
    ENV[Container App Environment<br/>ACA-ENV]
    APP[Container App<br/>default-app<br/>System-Assigned Identity]
    LAW --> ENV
    ENV --> APP
  end
  USER([Internet user]) -->|HTTPS, port 443| APP
  APP -->|stdout / metrics| LAW
```

## 💰 Cost & cleanup

This episode's resources scale to zero by default and typically cost **a few cents per day** at idle. Log Analytics ingestion is the only line item that grows with usage. **Run `terraform destroy` when you're done** — it tears down the whole resource group.

## Prerequisites

See the [root README](../README.md#prerequisites-do-this-once). Sign in with `az login` before continuing.

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Pins Terraform ≥ 1.6 and the `azurerm` / `random` providers. Auth comes from the Azure CLI / `ARM_SUBSCRIPTION_ID`. |
| [variables.tf](variables.tf) | Inputs: location, resource group name, ACA env name, Log Analytics workspace name. All have safe defaults. |
| [resource-group.tf](resource-group.tf) | Creates the resource group that owns everything else. |
| [log-workspace.tf](log-workspace.tf) | Provisions the Log Analytics workspace the ACA environment streams logs into. |
| [container-app.tf](container-app.tf) | Creates the ACA environment **and** the container app (`default-app`). External ingress on port 8081, single revision, system-assigned identity. |
| [outputs.tf](outputs.tf) | Exposes `app_url` (the public HTTPS URL) and `resource_group_name`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region for all resources. |
| `resource_group_name` | `string` | `ACA-RG` | Resource group name. |
| `aca_env_name` | `string` | `ACA-ENV` | Container App environment name. |
| `log_analytics_workspace_name` | `string` | `ACA-LOG` | Log Analytics workspace name. |

No required inputs — defaults work out of the box. To override, copy `terraform.tfvars.example` to `terraform.tfvars` and edit.

## Setup & deploy

```bash
cd 01-default

# (Optional) tweak inputs
cp terraform.tfvars.example terraform.tfvars

terraform init
terraform plan
terraform apply
```

## Verification

After `apply` finishes:

```bash
terraform output -raw app_url
# → https://default-app.<random>.<region>.azurecontainerapps.io

curl -i "$(terraform output -raw app_url)"
# → HTTP/2 200
```

You can also open the URL in a browser, or check the Azure Portal under **Container Apps → default-app → Log stream** to see live logs flowing into Log Analytics.

## Cleanup

```bash
terraform destroy
```

Confirm with `yes`. The whole resource group goes away — no orphaned resources.

## Try it yourself

- **Swap the image.** Replace `docker.io/lethinhlk/helloweb02:2.0` in [container-app.tf](container-app.tf) with any public image (e.g. `mcr.microsoft.com/azuredocs/containerapps-helloworld:latest`). Update `target_port` to match.
- **Scale rules.** Add `min_replicas` / `max_replicas` to the `template` block. ACA scales to zero by default.
- **Multiple revisions.** Change `revision_mode = "Multiple"` and `apply` again with a new image tag — Episode 03 covers this in depth.

## What's next

➡️ [Episode 02 — Workload Profiles](../02-workload-profile): dedicated compute tiers for Container Apps.
