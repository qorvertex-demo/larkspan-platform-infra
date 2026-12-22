module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.13.0"

  name = "larkspan-production"
  cidr = "10.40.0.0/16"

  azs              = ["us-west-2a", "us-west-2b", "us-west-2c"]
  private_subnets  = ["10.40.0.0/19", "10.40.32.0/19", "10.40.64.0/19"]
  public_subnets   = ["10.40.96.0/22", "10.40.100.0/22", "10.40.104.0/22"]
  database_subnets = ["10.40.112.0/24", "10.40.113.0/24", "10.40.114.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = false
}

resource "aws_security_group" "data" {
  name   = "larkspan-data"
  vpc_id = module.vpc.vpc_id

  ingress {
    description = "PostgreSQL and Redis from the cluster's nodes"
    from_port   = 5432
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = module.vpc.private_subnets_cidr_blocks
  }
}
