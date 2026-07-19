# 💙 Cisco ACI **Managed Node Connectivity Group** Terraform Module

> Manage a Cisco ACI **managed node connectivity group** — a fabric node-management policy (class `mgmtGrp`, DN `uni/infra/funcprof/grp-{name}`) referenced by name from node-management configuration elsewhere in the access-policy model — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI managed node connectivity group as one coherent, secure-by-default unit:

- 🧷 **The managed node connectivity group** (`aci_managed_node_connectivity_group.this`) — a fabric node-management policy in the ACI Management Information Tree (MIT), addressed by the Distinguished Name `uni/infra/funcprof/grp-{name}`.
- 🏷️ **The ACI annotation marker** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed objects are identifiable in APIC) is the only metadata field the live provider schema exposes for this resource.
- 🔑 **No parent DN, no credentials** — the group is created directly under the fixed, fabric-wide function profile container (`uni/infra/funcprof`); authentication and the APIC URL are the caller's provider concern and are never module variables.

> 💡 **Why it matters:** managed node connectivity groups give node-management configuration a stable, named identity in the fabric access-policy tree. Getting that identity and its annotation right once means every piece of node-management configuration that references it by name inherits a consistent, auditable posture.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  mncg["terraform-aci-managed-node-connectivity-group (this module)"]:::this
  cls["aci_managed_node_connectivity_group - class mgmtGrp - DN uni/infra/funcprof/grp-{name}"]:::keystone
  fnm["terraform-aci-fabric-node-member"]:::sib
  nme["terraform-aci-node-management-epg"]:::sib
  emn["terraform-aci-external-management-network"]:::sib

  apic -->|"provider configured by caller"| mncg
  mncg -->|"manages"| cls
  mncg -.->|"referenced by name (once modeled)"| fnm
  mncg -.->|"referenced by name (once modeled)"| nme
  emn -.->|"sibling node-management policy"| mncg

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The managed node connectivity group is a leaf object in the fabric node-management tree — it takes no parent DN and emits an `id` (its DN, `uni/infra/funcprof/grp-{name}`) and `name` for node-management configuration to reference once the provider schema exposes a typed relation to it.

## 🧬 What this module builds

```mermaid
graph TD
  n["managed_node_connectivity_group.name (required, immutable)"]:::in
  a["annotation"]:::in
  this["aci_managed_node_connectivity_group.this (keystone, mgmtGrp)"]:::this
  oid["output: id (DN uni/infra/funcprof/grp-{name})"]:::out
  onm["output: name"]:::out

  n --> this
  a --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_managed_node_connectivity_group` | `this` | 1 (keystone) | The managed node connectivity group (`mgmtGrp`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the group is a fabric node-management object created directly under the fixed `uni/infra/funcprof` container (no parent DN). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`managed_node_connectivity_group.name` is immutable.** Changing it forces replacement — a new group DN, and any node-management configuration still referencing the old name is affected on the next apply.
- ℹ️ **The live schema is minimal by design.** Unlike most of this suite's other standalone modules, `aci_managed_node_connectivity_group` currently exposes only `name` and `annotation` — no `name_alias`, `description`, `owner_key`/`owner_tag`, `annotations`/`tags`, or `relation_to_*` attributes. This module intentionally models nothing beyond what the schema exposes.
- ⚠️ **No parent-DN attribute exists at all.** This resource has no `parent_dn`/`tenant_dn` argument — it always lands at `uni/infra/funcprof/grp-{name}`, one fixed level under the fabric-wide function profile container. This module takes no parent-DN input.
- ℹ️ **The provider's own GUI-location note is out of step with the DN.** The published documentation lists `Tenants -> mgmt -> Managed Node Connectivity Groups` as the GUI path, but the resource's DN (`uni/infra/funcprof/grp-{name}`) places it in the fabric-infrastructure tree, not inside a tenant. This module follows the `## API Information` class/DN, the ground truth for placement.
- ℹ️ **`id` is the DN** (`uni/infra/funcprof/grp-{name}`), computed by APIC at create. It is the value downstream node-management configuration would consume once the provider models a typed relation to this object.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / delete a managed node connectivity group:** the `admin` role, or a custom role with **write** privilege on the fabric node-management / access-policy domain — this object lives in the fabric infrastructure tree, not inside a tenant's security domain.
- **Day-2 management:** can be delegated to a custom role **write**-scoped to fabric access-policy objects (the `infraInfra` subtree).
- **Referencing this group from node-management configuration:** needs **read** on this object to bind it by name.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required to exist first — the group is created directly under the fixed `uni/infra/funcprof` container, which the APIC provisions as part of the fabric infrastructure.
- A custom role scoped to fabric access-policy objects if you are delegating day-2 management away from `admin`.

## 📁 Module Structure

```
terraform-aci-managed-node-connectivity-group/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the managed_node_connectivity_group object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_managed_node_connectivity_group.this (keystone)
├── outputs.tf       # id (the DN) first, then name
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "oob-nodes"
  }
}

output "managed_node_connectivity_group_dn" {
  value = module.managed_node_connectivity_group.id # pass this (or .name) to node-management configuration
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `managed_node_connectivity_group` | `object({...})` | caller (group name + annotation) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Managed node connectivity group DN (`uni/infra/funcprof/grp-{name}`) — primary reference | node-management configuration modules that reference this group by name (once the provider models a typed relation) |
| `name` | Group name | name-based references; composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a group with secure defaults</strong></summary>

```hcl
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "oob-nodes"
  }
}
```

> 💡 The minimal call creates only the group. `annotation` is preserved as `orchestrator:terraform`, so the object is identifiable as Terraform-managed in APIC, and no permissive posture is introduced.
</details>

<details><summary><strong>2 · A group scoped to spine nodes</strong></summary>

```hcl
module "spine_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "spine-mgmt"
  }
}
```

> ℹ️ Name the group for the node role or connectivity posture it represents — this resource carries no descriptive field beyond `name` in the live schema, so the name itself is the primary documentation.
</details>

<details><summary><strong>3 · A group scoped to leaf nodes</strong></summary>

```hcl
module "leaf_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "leaf-mgmt"
  }
}
```

</details>

<details><summary><strong>4 · A custom annotation marker</strong></summary>

```hcl
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name       = "oob-nodes"
    annotation = "orchestrator:terraform:network-platform"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that marker.
</details>

<details><summary><strong>5 · An out-of-band (OOB) connectivity group</strong></summary>

```hcl
module "oob_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "oob-connectivity"
  }
}
```

> ℹ️ Use a name that captures intent (OOB vs. inband) since the resource has no `description` field in the live schema to record that context.
</details>

<details><summary><strong>6 · An inband connectivity group</strong></summary>

```hcl
module "inband_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "inband-connectivity"
  }
}
```

</details>

<details><summary><strong>7 · A per-site naming convention</strong></summary>

```hcl
module "dc1_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "dc1-mgmt-nodes"
  }
}
```

> 💡 Bake the site or pod into the name (e.g. `dc1-mgmt-nodes`) so multiple fabrics or environments sharing this module keep distinct, auditable identities.
</details>

<details><summary><strong>8 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy management —
# not a fabric-wide admin — for day-2 changes to an existing group.
provider "aci" {
  # username    = "svc-fabric-access-admin"  # a custom role, write-scoped to
  #                                           # the infraInfra subtree
  # private_key = var.apic_private_key        # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  managed_node_connectivity_group = { name = "oob-nodes" }
}
```

> 🔒 Creating fabric node-management policies does not require full fabric-wide `admin` — scope the login to a custom role with write on the `infraInfra` subtree. Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>9 · Many groups from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  connectivity_groups = {
    "oob-nodes"   = { name = "oob-nodes" }
    "inband-mgmt" = { name = "inband-mgmt" }
    "spine-mgmt"  = { name = "spine-mgmt" }
  }
}

module "managed_node_connectivity_groups" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  for_each = local.connectivity_groups

  managed_node_connectivity_group = each.value
}

output "managed_node_connectivity_group_dns" {
  value = { for k, m in module.managed_node_connectivity_groups : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a fleet of node connectivity groups from a single, auditable map.
</details>

<details><summary><strong>10 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  managed_node_connectivity_group = { name = "oob-nodes" }
}

output "managed_node_connectivity_group_dn"   { value = module.managed_node_connectivity_group.id }   # uni/infra/funcprof/grp-oob-nodes
output "managed_node_connectivity_group_name" { value = module.managed_node_connectivity_group.name }
```

</details>

<details><summary><strong>11 · Naming for future node-member wiring</strong></summary>

```hcl
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  managed_node_connectivity_group = { name = "pod1-oob" }
}

# A future relation on terraform-aci-fabric-node-member (once the provider models
# it) would consume module.managed_node_connectivity_group.name by reference.
```

> ℹ️ The live provider schema does not yet expose a typed relation from fabric node members to this object; this example documents the intended reference point so composition is ready when the schema adds one.
</details>

<details><summary><strong>12 · Environment-scoped naming (prod vs. non-prod)</strong></summary>

```hcl
module "prod_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  managed_node_connectivity_group = { name = "prod-oob-nodes" }
}

module "nonprod_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  managed_node_connectivity_group = { name = "nonprod-oob-nodes" }
}
```

> 💡 Keep production and non-production node-management groups under distinct names so any future relation wiring cannot cross environments by accident.
</details>

<details><summary><strong>13 · Rename as a planned migration</strong></summary>

```hcl
# Before: managed_node_connectivity_group = { name = "oob-nodes-old" }
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"
  managed_node_connectivity_group = { name = "oob-nodes-new" }
}
```

> ⚠️ `name` is immutable (force-new). Renaming replaces the group's DN; plan the change as a migration and re-point any name-based reference before applying.
</details>

<details><summary><strong>14 · Validation failure — invalid characters</strong></summary>

```hcl
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "oob nodes!" # fails: spaces and "!" are not permitted
  }
}
```

> ⚠️ This fails the module's `name` charset validation at plan time (`^[a-zA-Z0-9_.:-]+$`) rather than reaching the APIC with an invalid request.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — tenant → node connectivity group → (future) node-management wiring</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) A tenant, for context — this module's keystone is fabric-scoped and does
#    not nest under the tenant, but most fabrics provision both together.
module "tenant" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-tenant.git?ref=v1.0.0"
  tenant = { name = "core-prod", description = "Core production tenant" }
}

# 2) The keystone managed node connectivity group — a fabric node-management
#    leaf object, independent of the tenant above.
module "managed_node_connectivity_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-managed-node-connectivity-group.git?ref=v1.0.0"

  managed_node_connectivity_group = {
    name = "oob-nodes"
  }
}

# 3) A fabric node member that will eventually reference this group by name
#    once the provider models the relation.
module "fabric_node_member" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-node-member.git?ref=v1.0.0"
  # fabric_node_member references module.managed_node_connectivity_group.name
  # once the live provider schema exposes a typed relation to this resource
}

output "tenant_dn"                            { value = module.tenant.id }
output "managed_node_connectivity_group_dn"   { value = module.managed_node_connectivity_group.id }
```

> 🏗️ One managed node connectivity group in; a stable, name-referenced node-management identity out. This module's `id` and `name` are the single source of identity that node-management configuration wires into once the provider schema grows a typed relation.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `managed_node_connectivity_group` | `object({...})` | ✅ | — | The managed node connectivity group: `name` (required, immutable) plus `annotation`. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "managed_node_connectivity_group" {
  type = object({
    name       = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    annotation = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules)
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Managed node connectivity group Distinguished Name (`uni/infra/funcprof/grp-{name}`) | Primary cross-module reference. |
| `name` | Group name | For name-based references and composition / audit. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_managed_node_connectivity_group.this` is the single resource. The group is a leaf object in the fabric node-management tree; any node-management configuration that would reference it is owned by its own module.
- **No parent DN by design.** The live provider schema exposes no `parent_dn`/`tenant_dn` argument for this resource — it always lands at `uni/infra/funcprof/grp-{name}`, one fixed level under the fabric-wide function profile container, so this module takes no parent-DN input at all.
- **Minimal by the live schema, not by choice.** This resource currently exposes only `name` and `annotation` in the provider's schema — no metadata tail, no key-value lists, no typed relations. The module models exactly those two fields and nothing more, per this suite's rule of never inventing an argument the live schema does not carry.
- **Immutable identity.** `managed_node_connectivity_group.name` is force-new: a rename destroys and recreates the group. The two `validation` blocks reject names that violate the ACI length/character rules at plan time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation — nothing permissive is created by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `managed_node_connectivity_group.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the group carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `managed_node_connectivity_group` object type, runs the `name` validations, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): APIC-side name-collision checks, the computed DN returned as `id`, and any future relation resolution once the provider schema models a link to this object.

## 💬 Example Output

```text
$ terraform output
id   = "uni/infra/funcprof/grp-oob-nodes"
name = "oob-nodes"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `managed_node_connectivity_group.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `managed_node_connectivity_group.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| Changing `name` wants to destroy/recreate the group | `managed_node_connectivity_group.name` is immutable (force-new) | Treat a rename as a migration; update any name-based reference. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |
| No obvious way to wire this group to a node | The live provider schema exposes no typed relation from this resource yet | Track the resource in the provider release notes; until then, use `name` as a documented reference point. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_managed_node_connectivity_group`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/managed_node_connectivity_group)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `mgmtGrp` (the managed node connectivity group).
- Sibling modules: `terraform-aci-fabric-node-member`, `terraform-aci-node-management-epg`, `terraform-aci-external-management-network`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
