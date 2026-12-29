# The layers this one is built on, each applied by its own team from its own
# repository: the landing zone (the account it is applied in), network (the
# VPC, its subnets and security groups) and platform (the EKS cluster). Their
# outputs are read from their state.
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "larkspan-terraform-state"
    key    = "network/production.tfstate"
    region = "us-west-2"
  }
}

data "terraform_remote_state" "platform" {
  backend = "s3"
  config = {
    bucket = "larkspan-terraform-state"
    key    = "platform/production.tfstate"
    region = "us-west-2"
  }
}

data "terraform_remote_state" "landing_zone" {
  backend = "s3"
  config = {
    bucket = "larkspan-terraform-state"
    key    = "landing-zone/organization.tfstate"
    region = "us-west-2"
  }
}
