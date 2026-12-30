# argo-dr-terraform

Terraform for two Amazon EKS Auto Mode clusters, each with its own Argo CD capability:
a primary cluster in us-east-2 and a DR cluster in us-west-1.

This repository is infrastructure code. It is **not** an Argo CD source: do not register it
as a repository or Application in Argo CD. The Argo CD Applications created here reconcile
from a separate application repository (`git_repo_url` in `variables.tf`).

## Repository

https://github.com/asifmkh/argo-dr-terraform

```
git clone git@github.com:asifmkh/argo-dr-terraform.git
```

## Layout

| Path | Purpose |
|---|---|
| `versions.tf`, `providers.tf` | Terraform and provider requirements, with one AWS and Kubernetes provider alias per Region |
| `variables.tf`, `terraform.tfvars.example` | Inputs and a template for the local `terraform.tfvars` |
| `main.tf` | Instantiates the cluster module per Region, registers clusters, creates the Argo CD Applications, grants GitHub Actions access to DR |
| `modules/eks-argocd-cluster` | VPC, EKS Auto Mode cluster, IAM roles, Argo CD capability, metrics-server |
| `outputs.tf` | Cluster names and Argo CD server URLs |

## Usage

```
cp terraform.tfvars.example terraform.tfvars   # fill in the Identity Center values
terraform init
terraform apply -target=module.primary -target=module.dr
terraform apply
```

State files, `terraform.tfvars` and plan files are git-ignored. Do not commit them.
