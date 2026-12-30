# argo-dr-terraform

Terraform for two Amazon EKS Auto Mode clusters, each with its own Argo CD capability:
a primary cluster in us-east-2 and a DR cluster in us-west-1.

This repository is infrastructure code. It is **not** an Argo CD source: do not register it
as a repository or Application in Argo CD. The Argo CD Applications created here reconcile
from a separate application repository (`git_repo_url` in `variables.tf`).

## Usage

```
cp terraform.tfvars.example terraform.tfvars   # fill in the Identity Center values
terraform init
terraform apply -target=module.primary -target=module.dr
terraform apply
```

State files, `terraform.tfvars` and plan files are git-ignored. Do not commit them.
