# Episode 03 — Revisions & Sidecars

Two ACA concepts that are easy to mix up:

- A **revision** is an immutable snapshot of a Container App's spec — every time you change the template, ACA mints a new one. You control whether you keep one (`Single`) or many (`Multiple`) and how to split traffic.
- A **sidecar** is a *second container in the same template/revision*, sharing the lifecycle and (optionally) volumes with the main container.

This episode demonstrates both: a revision pinned by `revision_suffix`, and a main + sidecar pair sharing an `EmptyDir` volume.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 02 — Workload Profiles](../02-workload-profile) · **Next:** [Episode 04 — Observability](../04-app-insight)

---

## What you'll learn

- How `revision_mode` (`Single` vs `Multiple`) and `revision_suffix` work.
- How to run **two containers in the same revision** (sidecar pattern).
- How to share state between containers via an **EmptyDir** volume.
- A canonical sidecar use case: a logging/forwarding sidecar tailing a file the main app writes.

## Architecture

```mermaid
flowchart TB
  subgraph RG["Resource Group: ACA-REV-RG"]
    LAW[Log Analytics Workspace]
    ENV[Container App Environment]
    subgraph APP["Container App: hello-world-app (revision rev1)"]
      MAIN["main: hello-world-container-02<br/>writes /app-logs/access.log every 5 s"]
      VOL["EmptyDir volume<br/>shared-logs-volume<br/>mounted at /app-logs"]
      SIDE["sidecar: sidecar-log-forwarder<br/>tail -f /app-logs/access.log"]
      MAIN --- VOL
      VOL --- SIDE
    end
    LAW --> ENV
    ENV --> APP
  end
  USER([Internet user]) -->|HTTPS| MAIN
```

## 💰 Cost & cleanup

Same baseline as Episode 01 — minimal at scale-to-zero. Two containers per replica means slightly more compute when traffic is hot. **Run `terraform destroy` when done.**

## Prerequisites

See the [root README](../README.md#prerequisites-do-this-once).

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Terraform + provider versions. |
| [variables.tf](variables.tf) | Inputs (all defaulted). |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace. |
| [container-app.tf](container-app.tf) | Container App with `revision_suffix = "rev1"`, two containers, and a shared `EmptyDir` volume. Multi-revision traffic split is left commented inside as a "try it yourself" snippet. |
| [outputs.tf](outputs.tf) | `app_url`, `latest_revision_name`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-REV-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-REV-ENV` | ACA environment name. |
| `log_analytics_workspace_name` | `string` | `ACA-REV-LOG` | Log Analytics workspace. |

## Setup & deploy

```bash
cd 03-revision
terraform init
terraform apply
```

## Verification

```bash
curl -i "$(terraform output -raw app_url)"
terraform output latest_revision_name   # → hello-world-app--rev1
```

To watch the sidecar in action:

```bash
az containerapp logs show \
  --name hello-world-app \
  --resource-group "$(terraform output -raw resource_group_name)" \
  --container sidecar-log-forwarder \
  --follow
# → [Main App] Transaction succeeded at <timestamp>   (every 5s)
```

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **Multi-revision traffic split.** Change `revision_mode = "Multiple"` in [container-app.tf](container-app.tf), uncomment the two `traffic_weight` blocks (50/50), bump the image tag, and re-apply.
- **Replace the sidecar.** Swap the Alpine `tail -f` for an actual log shipper image (e.g. Fluent Bit) and forward to your Log Analytics workspace.
- **Persistent volume.** Switch the `EmptyDir` for an `AzureFile` mount so logs survive restarts.

## What's next

➡️ [Episode 04 — Observability](../04-app-insight): wire up Application Insights and OpenTelemetry.
