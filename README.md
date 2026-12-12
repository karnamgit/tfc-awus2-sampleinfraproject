# AWS sample application infrastructure

This repository contains separate Terraform roots for the Terrakube `dev` and `test` workspaces. Each root calls the `vpc` module from the Terrakube Registry at `terrakube-reg.localhost/simple/vpc/aws`, pinned to version `1.0.0`. Each environment declares its VPC CIDR and explicit public/private subnet CIDRs in its own `terraform.tfvars`. The module maps subnet list entries to sorted available standard AZs. NAT gateways are disabled by default to avoid ongoing charges. The workflow only plans; it never applies.

## Terrakube workspaces

Two API-driven Terraform workspaces are configured in the `simple` Terrakube organization. Do not select a VCS workflow; the GitHub Actions runner uploads each checked-out environment configuration through Terraform's `cloud` backend:

| Workspace | Working directory |
| --- | --- |
| `sample-app-dev` | `env/dev` |
| `sample-app-test` | `env/test` |

The workspace names and organization must match the `cloud` blocks in each directory's `versions.tf`. Use the available Terrakube Terraform version `1.17.3` and remote execution. Configure AWS credentials securely in each Terrakube workspace, preferably with a dedicated least-privilege IAM identity. At minimum, planning requires `ec2:DescribeAvailabilityZones` plus read permissions for any existing resources. Do not put AWS credentials in this repository or in GitHub Actions secrets.

Terrakube owns the state separately for each workspace using its configured state storage. No local `.tfstate` files are used. State can contain sensitive values; secure Terrakube's storage and backups.

## GitHub Actions

`.github/workflows/terraform-plan.yml` checks Terraform formatting on pull requests and pushes to `main`. For pushes and manual dispatches on `main`, it runs `terraform init`, `validate`, and a plan in each Terrakube workspace using the matching `env/<environment>` root. Plans execute remotely in Terrakube and the workflow never applies changes.

The workflow uses a repository-scoped GitHub Actions self-hosted Mac runner because it must reach the local Minikube API and Registry. Keep `minikube tunnel` running. The runner's Terraform CLI is version `1.6.6`; the cloud block delegates plans to Terrakube's workspace runtime. Add these repository Actions secrets:

| Secret | Purpose |
| --- | --- |
| `TERRAKUBE_API_TOKEN` | Terrakube PAT for CLI remote execution and workspace access |
| `TERRAKUBE_REGISTRY_TOKEN` | Terrakube token with permission to download private registry modules |

The workflow writes both credentials to a temporary Terraform CLI config with owner-only permissions. Restrict write access to this repository and protect `main`; self-hosted runners expose the local machine to repository workflows. Pull requests run formatting only and receive no Terrakube credentials.

Minikube also needs enough Docker Desktop memory for the Terrakube executor. The current 3 GiB Docker limit leaves insufficient memory for its JVM, so plans will remain queued or fail until Docker Desktop and the Minikube node have at least 6 GiB available. After increasing the limit and restarting Minikube, scale `deployment/terrakube-executor` to one replica and confirm it is ready.

## Environment inputs

`env/dev/terraform.tfvars` defines VPC CIDR `10.80.0.0/16`, with public subnets `10.80.1.0/24` and `10.80.2.0/24`, and private subnets `10.80.11.0/24` and `10.80.12.0/24`.

`env/test/terraform.tfvars` defines VPC CIDR `10.81.0.0/16`, with public subnets `10.81.1.0/24` and `10.81.2.0/24`, and private subnets `10.81.11.0/24` and `10.81.12.0/24`.

Each public/private subnet list must contain the same number of valid IPv4 CIDRs (one to three). Entries map by index to sorted available standard AZs in `us-west-2`. NAT gateways are off by default; enabling them incurs ongoing charges. Review each plan before any future apply.