# Episode 05 — Storage with Managed Identity

Connecting a Container App to Azure Blob Storage **without storing connection strings** anywhere. We provision a Storage Account + private blob container, give the app's System-Assigned managed identity the `Storage Blob Data Contributor` role, and inject only the public blob endpoint as an environment variable. The container uses the Azure SDK's default credential chain to authenticate.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 04 — Observability](../04-app-insight) · **Next:** [Episode 06 — Custom Domains](../06-custom-domain)

---

## What you'll learn

- Why **Managed Identity + RBAC** is the preferred pattern for Storage access (no rotating keys).
- How to grant `Storage Blob Data Contributor` to a Container App's system-assigned identity in Terraform.
- How to expose only the public blob endpoint to the container while keeping the container itself **private**.
- How to lock storage public access down to specific IPs via `network_rules`.

## Architecture

```mermaid
flowchart TB
  subgraph RG["Resource Group: ACA-STORAGE-RG"]
    LAW[Log Analytics Workspace]
    ENV[ACA Environment]
    APP["Container App<br/>hello-world-app<br/>System-Assigned Identity"]
    SA["Storage Account<br/>(Standard LRS)"]
    BC["Blob Container<br/>uploads (private)"]
    RA["Role Assignment<br/>Storage Blob Data Contributor"]
    LAW --> ENV
    ENV --> APP
    APP -.identity.-> RA
    RA -.scoped to.-> SA
    SA --> BC
    APP -->|"AAD token, HTTPS"| BC
  end
  USER([Internet user]) -->|HTTPS| APP
```

## 💰 Cost & cleanup

Storage at idle is essentially free (a few cents per month for the account itself). Egress and operations are pennies for normal demo traffic. **Run `terraform destroy` when done.**

## Prerequisites

- Root [prerequisites](../README.md#prerequisites-do-this-once).
- A globally unique **Storage Account name** (3-24 lowercase alphanumeric).

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Terraform + provider versions. |
| [variables.tf](variables.tf) | Inputs including `storage_account_name`, `container_name`, `storage_allowed_ips`. |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace. |
| [storage.tf](storage.tf) | Storage Account, private blob container `uploads`, network rules driven by `var.storage_allowed_ips`. |
| [container-app.tf](container-app.tf) | Container App + role assignment granting its system-assigned identity `Storage Blob Data Contributor` on the storage account. |
| [outputs.tf](outputs.tf) | `app_url`, `storage_account_name`, `storage_blob_endpoint`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-STORAGE-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-STORAGE-ENV` | ACA environment. |
| `log_analytics_workspace_name` | `string` | `ACA-STORAGE-LOG` | Log Analytics workspace. |
| `storage_account_name` | `string` | `acastorage17041110` | **Globally unique.** Replace with your own. |
| `container_name` | `string` | `uploads` | Name of the blob container. |
| `storage_allowed_ips` | `list(string)` | `[]` | IPs allowed to hit the storage account directly. Empty = ACA's identity is the only path in. |

## Setup & deploy

```bash
cd 05-storage
cp terraform.tfvars.example terraform.tfvars
# edit `storage_account_name` to a globally unique value
terraform init
terraform apply
```

## Verification

```bash
curl -i "$(terraform output -raw app_url)"
```

The sample image (`docker.io/lethinhlk/aca-storagemgmt:1.0`) provides a small UI for uploading/listing blobs. Authentication uses the managed identity automatically — there are no keys in the container.

To prove it from the CLI (using *your* identity):

```bash
SA=$(terraform output -raw storage_account_name)
az storage blob list --account-name "$SA" --container-name uploads --auth-mode login -o table
```

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **Lock storage down further.** Set `storage_allowed_ips = ["<your-ip>"]` in `terraform.tfvars` and re-apply. Default-deny kicks in automatically.
- **Switch to user-assigned identity.** Replace the `identity { type = "SystemAssigned" }` block with `UserAssigned` and reuse the identity across multiple apps.
- **Use the Azure SDK.** Drop the demo image, build your own using `DefaultAzureCredential` from the Azure SDK, and confirm it picks up the managed identity.

## What's next

➡️ [Episode 06 — Custom Domains](../06-custom-domain): bind your own hostname and certificate.
