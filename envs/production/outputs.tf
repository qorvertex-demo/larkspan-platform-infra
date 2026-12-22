output "commerce_db_address" {
  description = "Set as commerce-db's externalName in platform-deploy."
  value       = module.commerce_db.address
}

output "catalog_cache_address" {
  description = "Set as redis's externalName in platform-deploy."
  value       = aws_elasticache_replication_group.catalog_cache.primary_endpoint_address
}

output "registry" {
  value = "111111111111.dkr.ecr.us-west-2.amazonaws.com"
}
