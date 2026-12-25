# The reporting replica's database, and the bucket the nightly ERP export lands
# in. The database module is still on v1.1.0 (allowed_cidrs); v2.0.0 renames it.
module "reporting_db" {
  source        = "git::https://github.com/qorvertex-demo/larkspan-terraform-modules.git//modules/rds-postgres?ref=v1.1.0"
  identifier    = "larkspan-reporting"
  vpc_id        = data.terraform_remote_state.network.outputs.vpc_id
  subnet_ids    = data.terraform_remote_state.network.outputs.database_subnets
  allowed_cidrs = ["10.40.0.0/19", "10.40.32.0/19", "10.40.64.0/19"]
  environment   = "production"
  team          = "deployments"
}

module "erp_exports" {
  source      = "git::https://github.com/qorvertex-demo/larkspan-terraform-modules.git//modules/s3-bucket?ref=v2.0.0"
  name        = "larkspan-erp-exports"
  environment = "production"
  team        = "deployments"
}

output "reporting_db_endpoint" {
  value = module.reporting_db.endpoint
}
