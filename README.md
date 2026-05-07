# Learn with Me — Azure Container Apps

A hands-on Terraform tutorial series for Azure Container Apps (ACA), built one episode at a time. Each folder is a self-contained, working example you can deploy, inspect, and tear down.

> **Audience:** practitioners comfortable with Terraform basics who are new to Azure / ACA.
> **Shipping cadence:** episodes land iteratively. Watch / star the repo to follow along.
> **New to ACA?** Start with the **[Azure Container Apps Primer](docs/azure-container-apps-primer.md)** — what ACA is, how it works, when to pick it, and the concept cheat sheet.

---

## Episodes

| #  | Folder | Topic | Status |
|----|--------|-------|--------|
| 01 | [01-default/](01-default) | Hello ACA — your first Container App | ✅ ready |
| 02 | [02-workload-profile/](02-workload-profile) | Workload profiles — dedicated compute tiers | ✅ ready |
| 03 | [03-revision/](03-revision) | Revisions & sidecars — multi-container patterns | ✅ ready |
| 04 | [04-app-insight/](04-app-insight) | Observability — Application Insights + OpenTelemetry | ✅ ready |
| 05 | [05-storage/](05-storage) | Storage integration — Blob access via Managed Identity | ✅ ready |
| 06 | [06-custom-domain/](06-custom-domain) | Custom domains & managed certificates | ✅ ready |
| 07 | [07-private-endpoint/](07-private-endpoint) | Private networking — VNet + Private Endpoint | ✅ ready |
| 08 | [08-keda-mysql/](08-keda-mysql) | KEDA autoscaling + MySQL + Key Vault | ✅ ready |

---

## Prerequisites (do this once)

- An **Azure subscription** with permission to create resource groups.
- [Terraform](https://developer.hashicorp.com/terraform/install) **≥ 1.6**.
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) — sign in with `az login`.
- *(Optional)* set `ARM_SUBSCRIPTION_ID` if you have multiple subscriptions:
  ```bash
  export ARM_SUBSCRIPTION_ID="<your-subscription-guid>"
  ```

The Azure provider in every episode authenticates via the Azure CLI / environment variables — there are no hard-coded subscription IDs.

---

## How each episode is structured

Every folder contains:
- A short `README.md` with **what you'll learn**, an architecture diagram, file-by-file walkthrough, variable reference, deploy & verify steps, cost notes, and cleanup.
- A `terraform.tfvars.example` listing every required input.
- An `outputs.tf` (or equivalent) that surfaces the app URL / IP so you can verify with one `curl`.

### Typical workflow

```bash
cd 01-default
cp terraform.tfvars.example terraform.tfvars   # edit if needed
terraform init
terraform plan
terraform apply
curl "$(terraform output -raw app_url)"
# ... when done:
terraform destroy
```

---

## A note on container images

The example apps use images on Docker Hub under `docker.io/lethinhlk/...`. These are personal builds I use for the demos — you can pull and run them, but the source is not in this repo. **To customize**, swap the `image` value in `container-app.tf` for any image of your own.

---

## 💰 Cost & cleanup

Most episodes keep costs minimal (often pennies per hour at scale-to-zero). A few episodes — notably `07-private-endpoint/` (VM + Premium SKUs) and `08-keda-mysql/` (MySQL Flexible Server) — provision resources that **cost real money even when idle**. Each episode README has a cost callout. **Always run `terraform destroy` when you finish a session.**

---

## License

[MIT](LICENSE). Use freely, attribution appreciated.

## Security

These examples are written for **learning**, not production. See [SECURITY.md](SECURITY.md) for caveats and how to report a security issue.
