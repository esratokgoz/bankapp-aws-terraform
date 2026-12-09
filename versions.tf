# versions.tf = the TOOL LIST
# Which tools (and which versions) Terraform needs to build my infrastructure.

terraform {
  # Terraform itself must be version 1.10 or newer
  # (1.10+ is needed for S3 state locking, which we use in backend.tf)
  required_version = ">= 1.10.0"

  # Providers = plugins that let Terraform talk to a cloud ("the workers' toolbox")
  required_providers {
    aws = {
      source  = "hashicorp/aws" # the official AWS plugin
      version = "~> 6.0"        # use 6.x, never jump to 7 by surprise
    }

    # NEW: the key factory tool 🏭
    tls = {
      source  = "hashicorp/tls" # official plugin that makes keys
      version = "~> 4.0"        # use 4.x
    }
  }
}