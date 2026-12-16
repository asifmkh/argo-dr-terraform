terraform {
  required_version = ">= 1.9"
  required_providers {
    # aws_eks_capability requires a recent 6.x provider release
    aws        = { source = "hashicorp/aws", version = ">= 6.25" }
    kubernetes = { source = "hashicorp/kubernetes", version = "~> 2.35" }
  }
}
