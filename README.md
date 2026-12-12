# AWS sample application infrastructure

This Terraform root configuration creates an application VPC by calling the `vpc` module from the Terrakube Registry at `terrakube-reg.localhost/simple/vpc/aws`, pinned to version `1.0.0`. Environment-specific inputs live in `env/dev/terraform.tfvars` and `env/test/terraform.tfvars`; each file declares the VPC CIDR plus explicit public and private subnet CIDRs. Both target `us-west-2`; subnet list entries map to sorted available standard AZs. NAT gateways are disabled by default to avoid ongoing charges. No `terraform apply` is run by automation.

## GitHub Actions

The workflow at `.github/workflows/terraform-plan.yml` checks formatting on pull requests and pushes to `main`. For pushes to `main` and manual runs on `main`, it then initializes the Terrakube Registry module, validates the configuration, and runs a plan for both `dev` and `test` on a self-hosted Apple Silicon Mac runner, selecting the matching `env/<environment>/terraform.tfvars`. Plans use separate local state files and never apply changes.

Add a repository-scoped GitHub Actions runner with labels `self-hosted`, `macOS`, and `ARM64` on the Mac that should hold the state. Keep the runner service running. The plan job requires these GitHub repository Actions secrets:

| Secret | Purpose |
| --- | --- |
| `AWS_ACCESS_KEY_ID` | IAM access key allowed to read AWS configuration and plan the target resources |
| `AWS_SECRET_ACCESS_KEY` | Matching IAM secret access key |
| `AWS_SESSION_TOKEN` | Optional session token for temporary credentials |
| `TERRAKUBE_REGISTRY_TOKEN` | Terrakube token with permission to download private registry modules |
| `TERRAKUBE_REGISTRY_TOKEN` | Terrakube token with permission to download private registry modules |

Use a dedicated least-privilege IAM identity. At minimum, planning requires `ec2:DescribeAvailabilityZones`; permissions to read any existing managed resources are also needed. The workflow does not create resources, but its credentials should still be protected. Restrict write access to this repository and protect `main`, because self-hosted runners expose the machine to repository workflows. Configure the self-hosted runner on the Mac that can reach `terrakube-reg.localhost`; the registry token is written to a runner-temporary Terraform CLI config with owner-only permissions.

Pull requests run validation only and do not receive AWS credentials. Merges or direct commits to `main` run validation and then a plan. `workflow_dispatch` can manually run the same plan from `main`. An offline Mac runner leaves the plan job queued until it reconnects.

## Local state

The plan job stores each environment's state on the Mac runner at:

```text
~/.local/state/tfc-awus2-sampleinfraproject/dev/terraform.tfstate
~/.local/state/tfc-awus2-sampleinfraproject/test/terraform.tfstate
```

The workflow creates the directory with owner-only permissions and sets a restrictive umask. The state and lock files are outside the Git checkout and are excluded from Git. Terraform state can contain sensitive values; protect the Mac account and make private, access-controlled backups if needed. Since the workflow is plan-only, an initial run may not create the state file until a later apply. No apply step is configured, so new resources will remain proposed by plans.

Keep the environments' state files separate. Do not run plans or applies for the same environment concurrently from another machine or backend. The workflow serializes its matrix jobs and uses a separate concurrency group for each environment. This local-state setup does not create or trigger Terrakube dev/test workspaces. Running the same VPCs from Terrakube would create separate state; migrate the state owner before enabling that execution path.

## Inputs and outputs

Defaults are in `variables.tf`: `project_name`, `environment`, `aws_region`, `vpc_cidr`, `enable_nat_gateway`, and additional `tags`. The checked-in `env/dev/terraform.tfvars` and `env/test/terraform.tfvars` also define a `subnet_cidrs` object with separate `public` and `private` lists. Lists must each contain one to three valid IPv4 CIDRs and have equal lengths. Put secrets in GitHub Actions secrets, not in tfvars files. Additional private `.tfvars` files are ignored by Git.

The root module exports `vpc_id`, `public_subnet_ids`, and `private_subnet_ids`. Review the plan before any future apply. Enabling NAT gateways incurs AWS hourly and data-processing costs.
