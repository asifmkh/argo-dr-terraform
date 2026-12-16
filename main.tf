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

# ---------- GitHub Actions deploy access to the DR cluster ----------
# The role github-eks-deploy already exists (created outside Terraform, trusted
# only by repo asifmkh/eks-capability-test on main). Here it gets:
#   1. eks:DescribeCluster on the DR cluster (separate inline policy, so the
#      existing "deploy" policy is untouched)
#   2. an EKS access entry limited to one namespace (edit policy, not admin)
data "aws_caller_identity" "dr" {
  provider = aws.dr
}

locals {
  github_deploy_role_arn = "arn:aws:iam::${data.aws_caller_identity.dr.account_id}:role/${var.github_deploy_role_name}"
}

resource "aws_iam_role_policy" "github_dr_describe" {
  provider = aws.dr
  name     = "describe-${var.dr_cluster_name}"
  role     = var.github_deploy_role_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "eks:DescribeCluster"
      Resource = module.dr.cluster_arn
    }]
  })
}

resource "aws_eks_access_entry" "github_dr" {
  provider      = aws.dr
  cluster_name  = module.dr.cluster_name
  principal_arn = local.github_deploy_role_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "github_dr" {
  provider      = aws.dr
  cluster_name  = module.dr.cluster_name
  principal_arn = local.github_deploy_role_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
  access_scope {
    type       = "namespace"
    namespaces = [var.deploy_namespace]
  }
  depends_on = [aws_eks_access_entry.github_dr]
}

# The role cannot create namespaces, so Terraform creates it.
resource "kubernetes_namespace_v1" "deploy_dr" {
  provider = kubernetes.dr
  metadata {
    name = var.deploy_namespace
  }
  depends_on = [module.dr]
}
