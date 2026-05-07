# Episode 02 — Workload Profiles

ACA's **workload profiles** let you carve a Container App environment into named compute pools — Consumption, dedicated D-series, or GPU SKUs — and pin individual apps to the pool that fits. We'll define two profiles (UAT and Production) on one environment and bind a single Container App to the production pool.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 01 — Hello ACA](../01-default) · **Next:** [Episode 03 — Revisions & Sidecars](../03-revision)

---

## What you'll learn

- The difference between Consumption and **Workload Profiles** environment plans.
- How to declare multiple workload profiles on a single ACA environment.
- How to pin a Container App to a specific profile via `workload_profile_name`.
- How profile `minimum_count` / `maximum_count` controls capacity (and cost).

## Architecture

```mermaid
flowchart TB
  subgraph RG["Resource Group: ACA-WP-RG"]
    LAW[Log Analytics Workspace]
    subgraph ENV["ACA Environment (Workload Profiles plan)"]
      UAT["uat_profile<br/>D4, min 0 / max 10"]
      PROD["prod_profile<br/>D8, min 0 / max 10"]
    end
    APP[Container App<br/>default-app<br/>workload_profile_name = prod_profile]
    LAW --> ENV
    PROD --> APP
  end
  USER([Internet user]) -->|HTTPS| APP
```

## 💰 Cost & cleanup

Workload-profile environments are **dedicated capacity** — D-series VMs run even when the app is at zero replicas. Expect a few US$ per day per profile while infrastructure is up. **Run `terraform destroy` as soon as you're done.**

## Prerequisites

See the [root README](../README.md#prerequisites-do-this-once).

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Pins Terraform ≥ 1.6 + `azurerm`. |
| [variables.tf](variables.tf) | Inputs (all defaulted). |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace. |
| [container-app.tf](container-app.tf) | Declares the ACA env with two `workload_profile` blocks (`uat_profile` D4, `prod_profile` D8) and pins the app to `prod_profile`. |
| [outputs.tf](outputs.tf) | `app_url`, `workload_profile`, `resource_group_name`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-WP-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-WP-ENV` | ACA environment name. |
| `log_analytics_workspace_name` | `string` | `ACA-WP-LOG` | Log Analytics workspace. |

## Setup & deploy

```bash
cd 02-workload-profile
cp terraform.tfvars.example terraform.tfvars   # optional
terraform init
terraform apply
```

## Verification

```bash
curl -i "$(terraform output -raw app_url)"
terraform output workload_profile   # → "prod_profile"
```

In the Azure Portal, **Container Apps → default-app → Workload profile** shows the active binding; **Container App Environment → Workload profiles** lists both profiles.

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **Move the app to UAT.** Change `workload_profile_name = "uat_profile"` in [container-app.tf](container-app.tf) and re-apply.
- **Add a Consumption profile.** Add a third `workload_profile` block with `name = "consumption"` and `workload_profile_type = "Consumption"`.
- **Right-size.** Drop `prod_profile` to D2 to save cost while testing.

## What's next

➡️ [Episode 03 — Revisions & Sidecars](../03-revision): multi-container patterns and how revisions work.
