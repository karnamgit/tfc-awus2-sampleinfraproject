# AWS sample application infrastructure

This repository contains separate Terraform roots for the Terrakube `dev` and `test` workspaces. Each root calls the `vpc` module from the Terrakube Registry at `terrakube-reg.localhost/simple/vpc/aws`, pinned to version `1.0.0`. Each environment declares its VPC CIDR and explicit public/private subnet CIDRs in its own `terraform.tfvars`. The module maps subnet list entries to sorted available standard AZs. NAT gateways are disabled by default to avoid ongoing charges. The workflow only plans; it never applies.

## Terrakube workspaces

Create two Terraform workspaces in the `simple` Terrakube organization using this repository, branch `main`, and Terraform version `1.6.6`:

| Workspace | Working directory |
| --- | --- |
| `sample-app-dev` | `env/dev` |
| `sample-app-test` | `env/test` |

Use remote execution. Configure AWS credentials securely in each Terrakube workspace, preferably with a dedicated least-privilege IAM identity. At minimum, planning requires `ec2:DescribeAvailabilityZones` plus read permissions for any existing resources. Do not put AWS credentials in this repository or in GitHub Actions secrets.

The Terrakube workspace owns its state. Dev and test each have separate remote state managed by Terrakube; this repo has no local backend or committed state file. Protect Terrakube's state storage and backups because state can contain sensitive values.

## GitHub Actions

`.github/workflows/terraform-plan.yml` checks Terraform formatting on pull requests and pushes to `main`. Pushes and manual dispatches on `main` queue a plan for each Terrakube workspace and wait for each job to finish. It does not apply changes.

The trigger job runs on a repository-scoped GitHub Actions self-hosted Mac runner with labels `self-hosted`, `macOS`, and `ARM64`, because it must reach the local Minikube API at `http://terrakube-api.localhost`. Keep `minikube tunnel` running while jobs execute. Add these repository Actions secrets:

| Secret | Purpose |
| --- | --- |
| `TERRAKUBE_API_URL` | `http://terrakube-api.localhost` for this Minikube setup |
| `TERRAKUBE_API_TOKEN` | Terrakube PAT allowed to create and read jobs in the organization |
| `TERRAKUBE_ORGANIZATION_ID` | ID of the organization containing the workspaces |
| `TERRAKUBE_DEV_WORKSPACE_ID` | ID of `sample-app-dev` |
| `TERRAKUBE_TEST_WORKSPACE_ID` | ID of `sample-app-test` |
| `TERRAKUBE_PLAN_TEMPLATE_ID` | ID of a plan-only template |

Restrict write access to this repository and protect `main`; self-hosted runners expose the local machine to repository workflows. Pull requests run formatting only and receive no Terrakube token. Terrakube performs Terraform initialization, module download, validation, and planning inside each workspace.

## Environment inputs

`env/dev/terraform.tfvars` defines VPC CIDR `10.80.0.0/16`, with public subnets `10.80.1.0/24` and `10.80.2.0/24`, and private subnets `10.80.11.0/24` and `10.80.12.0/24`.

`env/test/terraform.tfvars` defines VPC CIDR `10.81.0.0/16`, with public subnets `10.81.1.0/24` and `10.81.2.0/24`, and private subnets `10.81.11.0/24` and `10.81.12.0/24`.

Each public/private subnet list must contain the same number of valid IPv4 CIDRs (one to three). Entries map by index to sorted available standard AZs in `us-west-2`. NAT gateways are off by default; enabling them incurs ongoing charges. Review each plan before any future apply.