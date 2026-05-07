# Security

## Scope of these examples

The Terraform in this repository is written for **teaching and experimentation**. Each episode trades safety for clarity: minimal RBAC, broad firewall rules in some demos, and small SKUs. Do **not** copy any episode straight into a production environment without a security review.

In particular:

- **`07-private-endpoint/`** ships an NSG rule that allows broad inbound access to the jump-host VM. Tighten `allowed_admin_cidrs` to your own IP before applying — and prefer SSH keys over the password variable.
- **`08-keda-mysql/`** allows Azure-services traffic to MySQL by default. Restrict `allowed_source_cidrs` for any non-throwaway use.
- All container images referenced under `docker.io/lethinhlk/...` are personal builds. Audit them yourself before deploying to a sensitive subscription.

## Reporting a vulnerability

If you find a security issue in the Terraform code or example container images, please open a private report via GitHub Security Advisories on this repository (Security → Report a vulnerability). Avoid filing public issues for sensitive findings.

## What is *not* a vulnerability

- Permissive defaults that are documented in the relevant episode README (the goal of those demos is to show the *unsafe* baseline before tightening it).
- Hard-coded resource names that must be globally unique (Key Vault, Storage Account) — these are intentionally surfaced as variables you must override.

Thanks for keeping the series safe to learn from.
