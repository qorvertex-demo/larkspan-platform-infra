terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    mongodbatlas = {
      source  = "mongodb/mongodbatlas"
      version = "~> 1.21"
    }
  }
  backend "s3" {
    bucket = "larkspan-terraform-state"
    key    = "envs/production.tfstate"
    region = "us-west-2"
  }
}

# Applied in the production account the landing zone creates (its pipeline's
# role is in the management account, where nothing of this belongs).
provider "aws" {
  region = "us-west-2"
  assume_role {
    role_arn = "arn:aws:iam::${data.terraform_remote_state.landing_zone.outputs.production_account_id}:role/OrganizationAccountAccessRole"
  }
}

provider "mongodbatlas" {}
