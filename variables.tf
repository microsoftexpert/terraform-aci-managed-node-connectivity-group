variable "managed_node_connectivity_group" {
  description = <<-EOT
    The ACI managed node connectivity group to manage (resource
    aci_managed_node_connectivity_group, class mgmtGrp, DN
    uni/infra/funcprof/grp-{name}).

    A managed node connectivity group is a fabric node-management policy that
    lives under the fixed, fabric-wide function profile container
    (uni/infra/funcprof) and is referenced by name from node-management
    configuration elsewhere in the access-policy model. It has no ACI parent
    variable of its own — the function profile is a single fixed container,
    not a per-instance object — so this module takes no parent DN input. The
    live provider schema for this resource currently exposes only identity and
    the annotation marker; the minimal call (only `name`) produces the safe
    object: the Terraform orchestrator annotation is preserved so the object is
    identifiable in APIC, and no permissive posture is introduced.

    object({
      name       = string                                     # REQUIRED. Group name; immutable — a change forces replacement. 1-64 chars.
      annotation = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
    })
  EOT

  type = object({
    name       = string
    annotation = optional(string, "orchestrator:terraform")
  })

  validation {
    condition     = length(var.managed_node_connectivity_group.name) >= 1 && length(var.managed_node_connectivity_group.name) <= 64
    error_message = "managed_node_connectivity_group.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.managed_node_connectivity_group.name))
    error_message = "managed_node_connectivity_group.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }
}
