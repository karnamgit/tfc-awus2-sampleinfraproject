# AWS sample application infrastructure

This Terraform root configuration creates an application VPC by calling the reusable [AWS VPC module](https://github.com/karnamgit/terraform-aws-vpc) at the pinned `v1.0.0` tag. Environment-specific inputs live in `env/dev/terraform.tfvars` and `env/test/terraform.tfvars`; the two environments use separate CIDR ranges and state files. Both target `us-west-2`, choose two available AZs, and create public/private subnet pairs. NAT gateways are disabled by default to avoid ongoing charges. No `terraform apply` is run by automation.

## GitHub Actions

The workflow at `.github/workflows/terraform-plan.yml` validates on pull requests and pushes to `main`. For pushes to `main` and manual runs on `main`, it then runs a plan for both `dev` and `test` on a self-hosted Apple Silicon Mac runner, selecting the matching `env/<environment>/terraform.tfvars`. Plans run one at a time and use separate state files. The workflow never applies changes.

Add a repository-scoped GitHub Actions runner with labels `self-hosted`, `macOS`, and `ARM64` on the Mac that should hold the state. Keep the runner service running. The plan job requires these GitHub repository Actions secrets:

| Secret | Purpose |
| --- | --- |
| `AWS_ACCESS_KEY_ID` | IAM access key allowed to read AWS configuration and plan the target resources |
| `AWS_SECRET_ACCESS_KEY` | Matching IAM secret access key |
| `AWS_SESSION_TOKEN` | Optional session token for temporary credentials |

Use a dedicated least-privilege IAM identity. At minimum, planning requires `ec2:DescribeAvailabilityZones`; permissions to read any existing managed resources are also needed. The workflow does not create resources, but its credentials should still be protected. Restrict write access to this repository and protect `main`, because self-hosted runners expose the machine to repository workflows.

Pull requests run validation only and do not receive AWS credentials. Merges or direct commits to `main` run validation and then a plan. `workflow_dispatch` can manually run the same plan from `main`. An offline Mac runner leaves the plan job queued until it reconnects.

## Local state

The plan job stores each environment's state on the Mac runner at:

```text
~/.local/state/tfc-awus2-sampleinfraproject/dev/terraform.tfstate
~/.local/state/tfc-awus2-sampleinfraproject/test/terraform.tfstate
```

The workflow creates the directory with owner-only permissions and sets a restrictive umask. The state and lock files are outside the Git checkout and are excluded from Git. Terraform state can contain sensitive values; protect the Mac account and make private, access-controlled backups if needed. Since the workflow is plan-only, an initial run may not create the state file until a later apply. No apply step is configured, so new resources will remain proposed by plans.

Keep the environments' state files separate. Do not run plans or applies for the same environment concurrently from another machine or backend. The workflow serializes its matrix jobs and uses a separate concurrency group for each environment.

## Inputs and outputs

Defaults are in `variables.tf`: `project_name`, `environment`, `aws_region`, `vpc_cidr`, `availability_zone_count`, `enable_nat_gateway`, and additional `tags`. The checked-in `env/dev/terraform.tfvars` and `env/test/terraform.tfvars` provide non-secret environment settings. Put secrets in GitHub Actions secrets, not in tfvars files. Additional private `.tfvars` files are ignored by Git.

The root module exports `vpc_id`, `public_subnet_ids`, and `private_subnet_ids`. Review the plan before any future apply. Enabling NAT gateways incurs AWS hourly and data-processing costs.
