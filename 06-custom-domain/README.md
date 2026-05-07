# Episode 06 — Custom Domains & Certificates

Bind your own hostname (`app.example.com`) to a Container App. Custom domains in ACA require a **two-step apply** because Azure can't bind a hostname until DNS records prove you own it. We'll deploy the app once to learn the validation token, configure DNS, then re-apply with the binding enabled.

> **Series:** [Learn with Me — Azure Container Apps](../README.md)
> **Prev:** [Episode 05 — Storage](../05-storage) · **Next:** [Episode 07 — Private Networking](../07-private-endpoint)

---

## What you'll learn

- Why ACA custom domains need a CNAME **and** an `asuid.<subdomain>` TXT record.
- How to extract `custom_domain_verification_id` and `default_fqdn` from Terraform outputs.
- The two-step apply pattern: deploy → configure DNS → re-apply with `custom_domain_name`.
- How to bind a BYO PFX cert via `azurerm_container_app_environment_certificate`.

## Architecture

```mermaid
flowchart LR
  USER([Internet user])
  DNS["DNS provider<br/>CNAME app → default_fqdn<br/>TXT asuid.app → verification_id"]
  subgraph AZURE["Azure"]
    CD["Custom Domain binding<br/>app.example.com"]
    APP["Container App<br/>hello-world-app"]
    CERT["BYO PFX cert<br/>(env-level)"]
  end
  USER -->|app.example.com| DNS
  DNS -->|CNAME resolution| CD
  CD --> APP
  CERT -.SNI binding.- CD
```

## 💰 Cost & cleanup

ACA itself doesn't charge for custom domains. The PFX cert (if you supply one) is a one-time purchase from your CA. Default-FQDN traffic is the same as Episode 01 — pennies. **Run `terraform destroy` when done.**

## Prerequisites

- Root [prerequisites](../README.md#prerequisites-do-this-once).
- A **domain you own** with access to its DNS records (any provider works — Azure DNS, Cloudflare, Route 53, GoDaddy…).
- *(Optional)* a PFX file for HTTPS. ACA-managed certificates aren't created in this Terraform — see "Try it yourself" for the portal flow.

## File walkthrough

| File | What it does |
|------|--------------|
| [provider.tf](provider.tf) | Terraform + provider versions. |
| [variables.tf](variables.tf) | Inputs incl. `custom_domain_name`, `certificate_pfx_path`, `certificate_password`. |
| [resource-group.tf](resource-group.tf) | Resource group. |
| [log-workspace.tf](log-workspace.tf) | Log Analytics workspace. |
| [container-app.tf](container-app.tf) | Container App with public ingress (default FQDN). |
| [custom-domain.tf](custom-domain.tf) | Conditional `azurerm_container_app_custom_domain` + (optional) `azurerm_container_app_environment_certificate`. Both are `count`-gated by the variables. |
| [outputs.tf](outputs.tf) | `default_fqdn`, `custom_domain_verification_id`, `custom_domain_url`. |

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `location` | `string` | `Southeast Asia` | Azure region. |
| `resource_group_name` | `string` | `ACA-CustomDomain-RG` | Resource group. |
| `aca_env_name` | `string` | `ACA-CustomDomain-ENV` | ACA environment. |
| `log_analytics_workspace_name` | `string` | `ACA-CustomDomain-LOG` | Log Analytics workspace. |
| `custom_domain_name` | `string` | `""` | The hostname to bind. Empty on the first apply. |
| `certificate_pfx_path` | `string` | `""` | Path to a PFX cert. Empty = bind hostname without HTTPS. |
| `certificate_password` | `string` | `""` (sensitive) | Password for the PFX file. |

## Setup & deploy

### Step 1 — first apply (no custom domain)

```bash
cd 06-custom-domain
cp terraform.tfvars.example terraform.tfvars
# leave custom_domain_name empty
terraform init
terraform apply

terraform output -raw default_fqdn
# → hello-world-app.<random>.<region>.azurecontainerapps.io

terraform output -raw custom_domain_verification_id
# → ABC123…
```

### Step 2 — configure DNS

At your DNS provider, for the subdomain you want to bind (e.g. `app.example.com`):

| Type | Name | Value |
|------|------|-------|
| `CNAME` | `app` | `<default_fqdn>` |
| `TXT` | `asuid.app` | `<custom_domain_verification_id>` |

Wait for both records to propagate (`dig +short app.example.com`, `dig +short TXT asuid.app.example.com`). Usually a minute or two.

### Step 3 — second apply (bind the domain)

Edit `terraform.tfvars`:

```hcl
custom_domain_name   = "app.example.com"
# Optional: HTTPS via your own PFX cert.
# certificate_pfx_path = "./certs/app.example.com.pfx"
# certificate_password = "..."
```

```bash
terraform apply
```

## Verification

```bash
terraform output -raw custom_domain_url
# → https://app.example.com

curl -i "$(terraform output -raw custom_domain_url)"
```

Without a cert (`certificate_pfx_path = ""`), the binding works but only over HTTP — your browser will warn on HTTPS.

## Cleanup

```bash
terraform destroy
```

## Try it yourself

- **ACA-managed certificate.** From the Azure Portal: **Container App → Custom domains → + Add custom domain → Managed certificate**. ACA will issue and rotate a free DigiCert cert. Add a `lifecycle { ignore_changes = [...] }` to the `azurerm_container_app_custom_domain` resource if you want Terraform to leave the cert binding alone.
- **Wildcard.** Bind `*.example.com` instead — same flow, but the TXT record sits at `asuid.example.com`.
- **Multiple domains.** Convert `azurerm_container_app_custom_domain` to a `for_each` over a `set(string)` of hostnames.

## What's next

➡️ [Episode 07 — Private Networking](../07-private-endpoint): drop the public ingress entirely and reach the app over a Private Endpoint.
