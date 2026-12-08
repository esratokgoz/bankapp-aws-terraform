# providers.tf = WHICH COMPANY and WHERE
# "Work with AWS, in Paris, and put my name stickers on everything you build."

provider "aws" {
  region = "eu-west-3" # Paris

  # Tags added automatically to EVERY resource Terraform creates
  # (so I don't have to write them again in each file)
  default_tags {
    tags = {
      Project   = "bankapp"
      Owner     = "esra"
      ManagedBy = "terraform" # tells anyone: "don't change this by hand, Terraform owns it"
    }
  }
}