# SCOPE.md — terraform-aci-managed-node-connectivity-group

## Design intent

This module manages a single Cisco ACI **managed node connectivity group** (`aci_managed_node_connectivity_group`,
class `mgmtGrp`, DN `uni/infra/funcprof/grp-{name}`) — a fabric node-management policy that lives under the
fixed, fabric-wide function profile container (`uni/infra/funcprof`). The group owns no configuration beyond
its own identity and annotation marker in the live provider schema; its purpose is to be referenced by name
from node-management configuration elsewhere in the access-policy model. This module keeps that object
small, identifiable (the `orchestrator:terraform` annotation is preserved), and secure by default, and emits
the group DN and name for downstream reference.

## In scope

- `aci_managed_node_connectivity_group.this` — the managed node connectivity group (single keystone).
  Includes only the fields the live provider schema exposes for this resource: `name` and `annotation`.

## Out of scope / consumed by DN

- The **function profile** (`uni/infra/funcprof`) itself is not managed here — it is a single fixed container
  under `uni/infra` and this module takes no parent DN variable for it.
- Any node-management object elsewhere in the access-policy model that would reference this group by name is
  owned by its own module; the live provider schema for this resource does not yet expose a typed
  `relation_to_*` attribute for that link, so this module emits `id` and `name` for a caller to wire once such
  a relation is available.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `managed_node_connectivity_group` | `object({ name, annotation })` | caller |

The managed node connectivity group is a fabric node-management object — it takes **no** parent DN (it is
created directly under the fixed `uni/infra/funcprof` container), and it never takes credentials or the APIC
URL (those are provider/caller configuration).

## 🔑 Required APIC Roles & Privileges

- **Create / delete a managed node connectivity group:** the `admin` role, or a custom role with **write**
  privilege on the fabric node-management / access-policy domain — this object lives in the fabric
  infrastructure tree, not inside a tenant's security domain.
- **Day-2 management:** may be delegated to a custom role scoped to **write** on fabric access-policy objects
  (the `infraInfra` subtree).
- **Referencing this group from node-management configuration:** needs **read** on this object to bind it by
  name.

## Cisco ACI Prerequisites

- A reachable APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, configured and
  authenticated by the caller (never in this module).
- In production, the provider set with `insecure = false` and proper CA trust (the provider default
  `insecure = true` is not a safe steady state).
- No parent object is required to exist first — the group is created directly under the fixed
  `uni/infra/funcprof` container, which the APIC provisions as part of the fabric infrastructure.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Managed node connectivity group DN (`uni/infra/funcprof/grp-{name}`) | node-management configuration modules that reference this group (once the provider exposes a typed relation) |
| `name` | Group name | composition / audit; name-based references |

## Provider gotchas

- `name` is immutable (force-new) — a change replaces the group; any configuration still referencing it by
  name is affected on the next apply.
- The live provider schema for `aci_managed_node_connectivity_group` currently exposes only `name` and
  `annotation` — no `name_alias`, `description`, `owner_key`/`owner_tag`, `annotations`/`tags`, or typed
  `relation_to_*` attributes. This module intentionally models nothing beyond what the schema exposes; do not
  add fields the resource does not carry.
- The published provider documentation's GUI location for this resource (`Tenants -> mgmt -> ...`) does not
  match its DN (`uni/infra/funcprof/grp-{name}`, a fabric-infrastructure path); the DN and class from the
  provider's `## API Information` section are the ground truth this module follows.
- Password authentication is subject to APIC login-rate thresholds; signature-based (X.509) auth is preferred
  for automation.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is
  `aci_managed_node_connectivity_group.this` and the group `id` (its DN) is emitted first for cross-module
  wiring.
- Per this suite's secure-by-default convention, the minimal call preserves the `orchestrator:terraform`
  annotation and manages nothing else — nothing permissive by omission.
- Per this suite's type-is-the-contract convention, `name` is length/character validated at plan time and no
  field is invented beyond the live provider schema.
- Per this suite's scope convention, the group takes no parent DN (it is a fabric-infrastructure object
  directly under the fixed `uni/infra/funcprof` container) and no provider configuration — authentication is
  the caller's concern.
