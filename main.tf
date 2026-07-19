# ── Keystone: the managed node connectivity group ───────────────────────────
# The managed node connectivity group (mgmtGrp) is a fabric node-management
# policy; its id is the Distinguished Name (DN)
# uni/infra/funcprof/grp-{name}. It takes no ACI parent variable — it is
# created directly under the fixed, fabric-wide function profile container
# (uni/infra/funcprof) and is consumed by name from node-management
# configuration elsewhere in the access-policy model. `name` is immutable — a
# change forces a new group.
resource "aci_managed_node_connectivity_group" "this" {
  name = var.managed_node_connectivity_group.name

  annotation = var.managed_node_connectivity_group.annotation
}
