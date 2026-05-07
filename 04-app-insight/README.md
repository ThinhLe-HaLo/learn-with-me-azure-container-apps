# Episode 04 — Observability with Application Insights

Adding **Application Insights** (workspace-based) to a Container App so an OpenTelemetry-instrumented app inside emits traces, metrics, and logs to a single Azure Monitor workspace. We also wire a **TCP startup probe** so ACA gives Flask + OpenTelemetry enough time to wake up before declaring the container unhealthy.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 03 — Revisions & Sidecars](../03-revision) · **Next:** [Episode 05 — Storage](../05-storage)

---

## What you'll learn

- How to provision a workspace-based Application Insights resource in Terraform.
- How to inject the connection string into a container as `APPLICATIONINSIGHTS_CONNECTION_STRING` (the value an OTel-instrumented app expects).
- How a **startup probe** prevents healthy-but-slow containers from being killed during boot.
- How Log Analytics is the underlying store — App Insights is just a UI/query layer over it.

## Architecture

```mermaid
flowchart TB
  subgraph RG["Resource Group: ACA-AI-RG"]
    LAW[Log Analytics Workspace]
    AI[Application Insights<br/>workspace-based]
    ENV[ACA Environment]
    APP["Container App<br/>hello-world-app<br/>env: APPLICATIONINSIGHTS_CONNECTION_STRING"]
    LAW --> ENV
    LAW --> AI
    ENV --> APP
    APP -->|OTel SDK| AI
  end
  USER([Internet user]) -->|HTTPS| APP
```

## 💰 Cost & cleanup

App Insights itself is free; **ingestion** is billed per-GB into Log Analytics (first 5 GB/month is free in many subscriptions). Idle costs are negligible. **Run `terraform destroy` when done.**

## Prerequisites

See the [root README](../README.md#prerequisites-do-this-once). The container image used here (`docker.io/lethinhlk/helloweb02:7.0`) is a personal build that's pre-instrumented with the OpenTelemetry Python SDK reading `APPLICATIONINSIGHTS_CONNECTION_STRING`. Swap in your own instrumented image if you prefer.

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Terraform + provider versions. |
| [variables.tf](variables.tf) | Inputs (all defaulted). |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace (shared with Application Insights). |
| [app-insight.tf](app-insight.tf) | `azurerm_application_insights` linked to the workspace, `application_type = "web"`. |
| [container-app.tf](container-app.tf) | Container App that injects the connection string and defines a TCP startup probe (5 s initial delay, 3 s interval, 10 failure threshold). |
| [outputs.tf](outputs.tf) | `app_url`, `app_insights_connection_string` (sensitive), `app_insights_instrumentation_key` (sensitive). |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-AI-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-AI-ENV` | ACA environment. |
| `log_analytics_workspace_name` | `string` | `ACA-AI-LOG` | Log Analytics workspace. |

## Setup & deploy

```bash
cd 04-app-insight
terraform init
terraform apply
```

## Verification

```bash
curl -i "$(terraform output -raw app_url)"
```

Then in the Azure Portal:

1. **Application Insights → app-insights-hello-world → Live metrics** — you should see request rate / latency in real time.
2. **Application Insights → Transaction search** — filter by request name, see traces.
3. **Log Analytics workspace → Logs**, run:
   ```kusto
   AppRequests | where TimeGenerated > ago(15m) | order by TimeGenerated desc
   ```

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **Add liveness/readiness probes** alongside the startup probe in [container-app.tf](container-app.tf). The startup probe gates the others — once it passes, the others begin running.
- **Sample at the edge.** Add `OTEL_TRACES_SAMPLER` env vars to the container to control trace sampling.
- **Auto-instrument with the agent.** Application Insights for ACA also supports the codeless agent — flip the `Application Insights` toggle on the Container App in Portal and compare the two flows.

## What's next

➡️ [Episode 05 — Storage](../05-storage): Blob Storage access from ACA via Managed Identity, no connection strings.
