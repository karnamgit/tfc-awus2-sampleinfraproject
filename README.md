# AWS sample application infrastructure

Root-level Terraform configuration that calls the `vpc` module from the Terrakube Registry (`terrakube-reg.localhost/simple/vpc/aws`, version `2.0.0`). It creates one VPC, one public subnet and one VM per environment. Environment values live only in `env/<environment>/terraform.tfvars`.

## Layout

| Path | Purpose |
| --- | --- |
| `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` | Shared configuration |
| `env/dev/terraform.tfvars` | Dev values (VPC `10.80.0.0/16`, subnet `10.80.1.0/24`) |
| `env/test/terraform.tfvars` | Test values (VPC `10.81.0.0/16`, subnet `10.81.1.0/24`) |

## Terrakube workspaces

Two API-driven workspaces in the `simple` organization, both tagged `sample-app`:

| Workspace | Var file |
| --- | --- |
| `sample-app-dev` | `env/dev/terraform.tfvars` |
| `sample-app-test` | `env/test/terraform.tfvars` |

The `cloud` block selects workspaces by tag; choose one with `TF_WORKSPACE`:

```sh
TF_WORKSPACE=sample-app-dev terraform plan -var-file=env/dev/terraform.tfvars
```

Configure AWS credentials in each Terrakube workspace, not in this repository or in GitHub Actions secrets. The module must be published to the registry as `2.0.0` from `terraform-aws-vpc`.

## GitHub Actions

`.github/workflows/terraform-plan.yml` checks formatting on pull requests and pushes to `main`. On `main` it runs `init`, `validate` and a plan for each environment on a self-hosted Mac runner (needs `minikube tunnel` running). It never applies. Required repository secrets: `TERRAKUBE_API_TOKEN` and `TERRAKUBE_REGISTRY_TOKEN`.
