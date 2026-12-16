output "primary_cluster_name" { value = module.primary.cluster_name }
output "dr_cluster_name" { value = module.dr.cluster_name }
output "primary_argocd_url" { value = module.primary.argocd_server_url }
output "dr_argocd_url" { value = module.dr.argocd_server_url }
