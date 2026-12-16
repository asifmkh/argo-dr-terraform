output "cluster_name" { value = aws_eks_cluster.this.name }
output "cluster_arn" { value = aws_eks_cluster.this.arn }
output "cluster_endpoint" { value = aws_eks_cluster.this.endpoint }
output "cluster_ca" { value = aws_eks_cluster.this.certificate_authority[0].data }
output "argocd_namespace" { value = "argocd" }
output "argocd_server_url" { value = aws_eks_capability.argocd.configuration[0].argo_cd[0].server_url }
