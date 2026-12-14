terraform {
  required_version = ">= 1.2.0"

  # Select the workspace per environment with TF_WORKSPACE (sample-app-dev, sample-app-test).
  cloud {
    hostname     = "terrakube-api.localhost"
    organization = "simple"

    workspaces {
      tags = ["sample-app"]
    }
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 6.0"
    }
  }
}
