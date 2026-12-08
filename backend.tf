# backend.tf = WHERE IS THE NOTEBOOK?
# Terraform keeps its state file (the notebook) in my S3 bucket, not on my laptop.

terraform {
  backend "s3" {
    bucket       = "esra-bankapp-tfstate-965984382069" # the bucket my script created
    key          = "bankapp/terraform.tfstate"         # the file name (path) inside the bucket
    region       = "eu-west-3"                         # Paris
    encrypt      = true                                # keep the notebook locked
    use_lockfile = true                                # only one person can write at a time
  }
}