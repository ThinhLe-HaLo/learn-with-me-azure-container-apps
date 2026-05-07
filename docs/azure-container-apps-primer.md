# Azure Container Apps — A Primer

Before diving into the episodes, here's the conceptual map. If you can answer "what is an ACA environment vs a Container App?" and "when would I pick ACA over App Service or AKS?", skip ahead.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **First episode:** [01 — Hello ACA](../01-default)

---

## What is Azure Container Apps?

**Azure Container Apps (ACA)** is Microsoft's serverless container platform: you give Azure a container image and a few knobs (CPU, memory, scale rules, ingress), and Azure runs it. No VMs, no Kubernetes manifests, no ingress controllers, no cert-manager, no node pools to size. Underneath it's a managed Kubernetes + KEDA + Dapr + Envoy stack — but you never see any of those primitives.

In one sentence: **ACA is "Heroku-class" simplicity on Azure with serverless scale-to-zero, KEDA-driven autoscaling, and built-in HTTPS.**

## How it works (the 30-second mental model)

```mermaid
flowchart LR
  IMG[Container image<br/>e.g. on Docker Hub or ACR]
  subgraph ENV["Container App Environment (the boundary)"]
    direction TB
    APP1["Container App A<br/>1..N replicas"]
    APP2["Container App B<br/>1..N replicas"]
    APP3["Container App C<br/>1..N replicas"]
  end
  LAW[Log Analytics Workspace]
  USER([Internet user])
  IMG --> APP1
  USER -->|HTTPS| APP1
  ENV -->|logs + metrics| LAW
```

- A **Container App Environment** is the network/security/observability boundary. Apps in the same environment share a VNet (or none), a Log Analytics workspace, and a Dapr control plane.
- A **Container App** is the workload — the thing that runs your image. It owns its own ingress (or not), identity, scale rules, and revisions.
- A **revision** is an immutable snapshot of the app's spec. Every change to the template mints a new one. You can keep one (`Single` mode) or many with traffic-splitting (`Multiple` mode).
- A **replica** is a running instance of a revision. Scale rules grow/shrink the replica count automatically.

That's the entire model. Episodes 01–08 each illuminate one slice of it.

## When ACA fits — and when it doesn't

| You have… | Use |
|-----------|-----|
| Stateless HTTP services, jobs, or event consumers in containers | **ACA** ✅ |
| Want scale-to-zero + per-second billing for spiky traffic | **ACA** ✅ |
| Long-running stateful workloads (StatefulSets, PVCs, exotic networking) | **AKS** |
| Single-region web apps with built-in deploy slots, language runtimes | **App Service** |
| Pure event/HTTP functions with cold-start tolerance | **Azure Functions** |
| One-off "just run this container" with no scaling | **ACI** |

Rule of thumb: **try ACA first; reach for AKS only when you outgrow it.**

## Benefits at a glance

- **Zero infrastructure ops.** No nodes, no upgrades, no `kubectl`.
- **Scale to zero.** Pay nothing while idle (Consumption plan).
- **Event-driven autoscaling via KEDA.** Out-of-the-box scalers for HTTP, queues, Service Bus, Kafka, CPU/memory, custom metrics. (See [Episode 08](../08-keda-mysql).)
- **Multi-revision traffic splitting.** Blue/green and canary deployments are a single Terraform field. (See [Episode 03](../03-revision).)
- **Built-in HTTPS + custom domains + managed certs.** No Let's Encrypt plumbing. (See [Episode 06](../06-custom-domain).)
- **Managed Identity + Azure RBAC native.** No connection strings or SAS tokens needed for Azure-resource access. (See [Episode 05](../05-storage).)
- **Workload profiles** for dedicated/GPU compute when you need them. (See [Episode 02](../02-workload-profile).)
- **Private networking with Private Endpoints** for fully internal apps. (See [Episode 07](../07-private-endpoint).)
- **Dapr building blocks** (state, pub/sub, secrets, bindings) — opt-in per app, no extra deployment.

## Core concepts cheat sheet

| Term | What it is |
|------|-----------|
| **Environment** | Network/security boundary. One per VNet. Holds workload profiles, Dapr config, the Log Analytics link. |
| **Container App** | The workload. Has ingress, identity, secrets, revisions, scale rules. |
| **Revision** | Immutable snapshot. New on every template change. Identified by `revision_suffix`. |
| **Replica** | A running pod-equivalent. Scale rules grow/shrink the replica count. |
| **Ingress** | External or internal HTTPS endpoint. `target_port` is your container's listening port; ACA terminates TLS. |
| **Scale rule** | KEDA-backed: HTTP, TCP, queue length, CPU, custom (Prometheus, Kafka, etc.). |
| **Workload profile** | Named compute pool inside an environment. Consumption (serverless) or D/E/GPU dedicated SKUs. |
| **Identity** | System-Assigned (one per app, lifecycle-bound) or User-Assigned (shareable). Use for RBAC. |
| **Secret** | App-scoped value, optionally sourced from Key Vault via identity. Referenced from env vars. |
| **Dapr** | Optional opt-in sidecar for state/pub-sub/secrets/bindings/service-invocation. |

## Pricing model in 60 seconds

ACA bills three things on the **Consumption plan**:

1. **vCPU-seconds** while a replica is running.
2. **Memory GiB-seconds** while a replica is running.
3. **HTTP requests** (the first 2M per month are free).

Idle apps that scale to zero cost **nothing**. The first 180,000 vCPU-seconds + 360,000 GiB-seconds per month are also free.

**Workload Profile** environments add the underlying VM cost (D-series, E-series, or GPU SKUs) on top — that capacity runs whether your app is busy or not. Use it when you need predictable performance, larger memory, or GPU.

Cross-cutting costs you'll also see in this series: Log Analytics ingestion (per GB), Key Vault operations (per 10k), Storage / MySQL, public IPs, etc. Each episode README has a 💰 callout.

## What you should skim before starting

- [Microsoft Learn — Azure Container Apps overview](https://learn.microsoft.com/azure/container-apps/overview)
- [KEDA scalers reference](https://keda.sh/docs/latest/scalers/) — the menu of autoscaling triggers ACA exposes
- [Terraform `azurerm_container_app` resource docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app)

You don't need to read any of these front-to-back — the episodes will reference them where relevant.

## Ready?

➡️ Start with [Episode 01 — Hello ACA](../01-default).
