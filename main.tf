module "primary" {
  source    = "./modules/eks-argocd-cluster"
  providers = { aws = aws.primary }

  cluster_name          = var.primary_cluster_name
  kubernetes_version    = var.kubernetes_version
  vpc_cidr              = "10.10.0.0/16"
  idc_instance_arn      = var.idc_instance_arn
  idc_region            = var.idc_region
  argocd_admin_group_id = var.argocd_admin_group_id
}

module "dr" {
  source    = "./modules/eks-argocd-cluster"
  providers = { aws = aws.dr }

  cluster_name          = var.dr_cluster_name
  kubernetes_version    = var.kubernetes_version
  vpc_cidr              = "10.20.0.0/16"
  idc_instance_arn      = var.idc_instance_arn
  idc_region            = var.idc_region
  argocd_admin_group_id = var.argocd_admin_group_id
}

# Register each cluster in the Argo CD hub that runs on it. Argo CD looks for
# secrets labelled secret-type=cluster. ApplicationSets select targets on
# active=true, so a cluster without that label is registered but never reconciled.
resource "kubernetes_secret_v1" "primary_spoke" {
  provider = kubernetes.primary
  metadata {
    name      = "cluster-${var.primary_cluster_name}"
    namespace = module.primary.argocd_namespace
    labels = {
      "argocd.argoproj.io/secret-type" = "cluster"
      "active"                         = "true"
    }
  }
  data = {
    name    = var.primary_cluster_name
    server  = module.primary.cluster_arn
    project = "default"
  }
  depends_on = [module.primary]
}

resource "kubernetes_secret_v1" "dr_spoke" {
  provider = kubernetes.dr
  metadata {
    name      = "cluster-${var.dr_cluster_name}"
    namespace = module.dr.argocd_namespace
    labels = {
      "argocd.argoproj.io/secret-type" = "cluster"
      # No "active" label on purpose: nothing reconciles here until failover.
      # Failover: kubectl label secret cluster-<dr name> -n argocd active=true
    }
  }
  data = {
    name    = var.dr_cluster_name
    server  = module.dr.cluster_arn
    project = "default"
  }
  depends_on = [module.dr]
}
