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
  default = "argo-test-cluster-useast2"
}

variable "dr_cluster_name" {
  type    = string
  default = "argo-test-cluster-us-west1"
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

variable "tags" {
  type    = map(string)
  default = { project = "argo-dr-test" }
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
