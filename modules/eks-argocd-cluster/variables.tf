variable "cluster_name" { type = string }
variable "kubernetes_version" { type = string }
variable "vpc_cidr" { type = string }
variable "idc_instance_arn" { type = string }
variable "idc_region" { type = string }
variable "argocd_admin_group_id" {
  type    = string
  default = ""
}
variable "argocd_admin_user_id" {
  type    = string
  default = ""
}
