# Episode 08 — KEDA Autoscaling + MySQL + Key Vault

The grand finale. A Container App that talks to a managed **MySQL Flexible Server**, pulls its DB password from **Azure Key Vault** via Managed Identity, and is set up to autoscale against an external signal using **KEDA**. We'll also walk through the RBAC propagation gymnastics that makes the whole thing reliably re-runnable.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 07 — Private Networking](../07-private-endpoint)

---

## What you'll learn

- How to provision **MySQL Flexible Server** with a user-assigned managed identity.
- How to store the DB password as a **Key Vault secret** and reference it from the Container App's `secret` block via `key_vault_secret_id` (no plaintext in env vars).
- The **two-stage RBAC** trick (`time_sleep` after each role assignment) needed because Azure RBAC is eventually consistent.
- How to firewall MySQL down to a CIDR allow-list with `for_each` over `var.allowed_source_cidrs`.
- Where KEDA scale rules live in a Container App template (and why they're left commented out as a "try it yourself" extension).

## Architecture

```mermaid
flowchart TB
  subgraph RG["Resource Group: ACA-KEDA-RG"]
    LAW[Log Analytics Workspace]
    ENV[ACA Environment]
    APP["Container App<br/>hello-world-app<br/>System-Assigned Identity"]
    KV["Key Vault<br/>(RBAC-authorized)"]
    SECRET["Secret: mysql-db-password"]
    UAI["User-Assigned Identity<br/>(MySQL)"]
    MYSQL["MySQL Flexible Server<br/>B_Standard_B1ms"]
    DB["sinhvien_db"]
    LAW --> ENV
    ENV --> APP
    KV --> SECRET
    APP -.identity, KV Secrets Officer.-> SECRET
    APP -->|TCP 3306| MYSQL
    MYSQL --- UAI
    UAI -.identity, KV Administrator.-> KV
    MYSQL --> DB
  end
```

## 💰 Cost & cleanup

This episode is the **most expensive** in the series:
- MySQL Flexible Server `B_Standard_B1ms` ≈ US$15-25/month even idle.
- Key Vault: pennies per month.
- ACA scale-to-zero applies normally.

**Plan to spin this up, kick the tires, and `terraform destroy` the same day.**

## Prerequisites

- Root [prerequisites](../README.md#prerequisites-do-this-once).
- A **globally unique Key Vault name** (3-24 chars, alphanumeric + hyphens). Note: Azure soft-deletes Key Vaults — if you re-create with the same name within 7 days you'll need `az keyvault recover`.
- A strong MySQL admin password.

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Terraform + provider versions. |
| [variables.tf](variables.tf) | Inputs incl. required `sql_password` (sensitive) and `key_vault_name`; optional `allowed_source_cidrs`. |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace. |
| [azure_mysql.tf](azure_mysql.tf) | MySQL Flexible Server, user-assigned identity, firewall (`allow-azure-services` + per-CIDR rules from `allowed_source_cidrs`), database, `require_secure_transport = OFF` config. |
| [azure_keyvault.tf](azure_keyvault.tf) | Key Vault, two staged role assignments (`tf_runner_rg_role` then `tf_runner_kv_role`) with `time_sleep` waits, the password secret, and role assignments granting the ACA app and the MySQL identity access. |
| [container-app.tf](container-app.tf) | Container App that pulls `mysql-db-password` from KV via its system-assigned identity, sets `DB_HOST`/`DB_USER`/`DB_NAME`/`DB_PASS` env vars. KEDA + queue scale rule snippets are commented inside as a "try it yourself" extension. |
| [outputs.tf](outputs.tf) | `app_url`, `mysql_fqdn`, `key_vault_uri`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-KEDA-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-KEDA-ENV` | ACA environment. |
| `log_analytics_workspace_name` | `string` | `ACA-KEDA-LOG` | Log Analytics workspace. |
| `storage_account_name` | `string` | `acakedastorage` | (Reserved for KEDA queue extension.) |
| `queue_storage_name` | `string` | `aca-queue` | (Reserved for KEDA queue extension.) |
| `sql_server_name` | `string` | `azuresqlproserver` | MySQL server name. |
| `sql_userlogin` | `string` | `azureadmin` | MySQL admin login. |
| `sql_password` | `string` | — *(required, sensitive)* | MySQL admin password. |
| `key_vault_name` | `string` | — *(required)* | Globally unique Key Vault name. |
| `database_name` | `string` | `sinhvien_db` | Database to create. |
| `allowed_source_cidrs` | `list(string)` | `[]` | CIDRs allowed inbound to MySQL (in addition to Azure services). |

## Setup & deploy

```bash
cd 08-keda-mysql
cp terraform.tfvars.example terraform.tfvars
# edit sql_password + key_vault_name (must be globally unique)
terraform init
terraform apply
```

⏱️ The two `time_sleep` resources add **~5 minutes** to apply time. That's intentional — without them, the Key Vault secret write or the role assignments fail intermittently because Azure RBAC propagation lags.

## Verification

```bash
curl -i "$(terraform output -raw app_url)"
```

The sample image (`docker.io/lethinhlk/loginsinhvien_mgmt:1.0`) is a small student-management UI that proves the DB connection works end-to-end.

To inspect:

```bash
terraform output mysql_fqdn       # → <name>.mysql.database.azure.com
terraform output key_vault_uri    # → https://<kv-name>.vault.azure.net/

# Read the secret back through your own RBAC permissions:
az keyvault secret show \
  --vault-name "$(terraform output -raw key_vault_uri | awk -F'/' '{print $3}' | awk -F'.' '{print $1}')" \
  --name mysql-db-password \
  --query value -o tsv
```

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **Enable KEDA autoscaling.** In [container-app.tf](container-app.tf), uncomment the `custom_scale_rule` / `azure_queue_scale_rule` block and the `null_resource` workaround that flips the rule's identity to `System` after creation. Provision the storage queue separately and queue a few messages to watch replicas spin up.
- **Tighten MySQL.** Set `require_secure_transport = ON` in [azure_mysql.tf](azure_mysql.tf), update the connection string in your app to require TLS, and re-deploy.
- **Replace KV secret with workload identity.** Use [Workload Identity Federation](https://learn.microsoft.com/azure/active-directory/workload-identities/workload-identity-federation) so the app authenticates to MySQL via AAD token instead of password — no Key Vault required.

## What's next

This is the last episode in the v1 series. Future "Learn with Me" episodes might cover:
- Azure Front Door + ACA
- Dapr building blocks
- ACA Jobs (one-off / scheduled)
- Multi-region active-active deployments

Watch the repo to find out.
