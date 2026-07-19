output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the managed node connectivity group —
    uni/infra/funcprof/grp-{name}. This is the primary cross-module
    reference: node-management configuration elsewhere in the access-policy
    model references this group by name or DN.
  EOT
  value       = aci_managed_node_connectivity_group.this.id
}

output "name" {
  description = "The managed node connectivity group name (mgmtGrp.name)."
  value       = aci_managed_node_connectivity_group.this.name
}
