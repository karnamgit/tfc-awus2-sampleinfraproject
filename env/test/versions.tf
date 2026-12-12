terraform {
  required_version = ">= 1.2.0"

  cloud {
    hostname     = "terrakube-api.localhost"
    organization = "simple"

    workspaces {
      name = "sample-app-test"
    }
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 6.0"
    }
  }
}