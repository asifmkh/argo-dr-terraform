variable "primary_region" {
  type    = string
  default = "us-east-2"
}

variable "dr_region" {
  type    = string
  default = "us-west-1"
}

variable "primary_cluster_name" {
  type    = string
  default = "eks-argo-demo-use2"
}

variable "dr_cluster_name" {
  type    = string
  default = "eks-argo-demo-usw1"
}

variable "kubernetes_version" {
  type    = string
  default = "1.33"
}

variable "idc_instance_arn" {
  description = "ARN of the IAM Identity Center instance used for Argo CD login"
  type        = string
}

variable "idc_region" {
  description = "Region of the IAM Identity Center instance"
  type        = string
}

variable "argocd_admin_group_id" {
  description = "Identity Center group ID granted Argo CD ADMIN. Leave empty to skip RBAC mapping."
  type        = string
  default     = ""
}

variable "argocd_admin_user_id" {
  description = "Identity Center user ID granted Argo CD ADMIN. Leave empty to skip."
  type        = string
  default     = ""
}

variable "git_repo_url" {
  description = "Git repository Argo CD reconciles from"
  type        = string
  default     = "https://github.com/asifmkh/eks-demo.git"
}

variable "git_revision" {
  type    = string
  default = "main"
}

variable "git_path" {
  description = "Path inside the repo holding the manifests"
  type        = string
  default     = "."
}

variable "tags" {
  type    = map(string)
  default = { project = "eks-argo-demo" }
}

variable "github_deploy_role_name" {
  description = "Existing IAM role assumed by GitHub Actions (OIDC) to deploy to the DR cluster"
  type        = string
  default     = "github-eks-deploy"
}

variable "deploy_namespace" {
  description = "Namespace the GitHub role may deploy into on the DR cluster"
  type        = string
  default     = "blog-test"
}
