provider "aws" {
  alias  = "primary"
  region = var.primary_region
  default_tags { tags = var.tags }
}

provider "aws" {
  alias  = "dr"
  region = var.dr_region
  default_tags { tags = var.tags }
}

# Kubernetes providers are used only to register each cluster in its own
# Argo CD hub. They authenticate with short-lived EKS tokens.
provider "kubernetes" {
  alias                  = "primary"
  host                   = module.primary.cluster_endpoint
  cluster_ca_certificate = base64decode(module.primary.cluster_ca)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", var.primary_cluster_name, "--region", var.primary_region]
  }
}

provider "kubernetes" {
  alias                  = "dr"
  host                   = module.dr.cluster_endpoint
  cluster_ca_certificate = base64decode(module.dr.cluster_ca)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", var.dr_cluster_name, "--region", var.dr_region]
  }
}
