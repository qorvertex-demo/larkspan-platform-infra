# The managed data stores. Services reach them by the names platform-deploy
# gives them: commerce-db and redis (ExternalName Services for the endpoints
# below), and review-service by the Atlas cluster's address.

# The commerce database. Its schema belongs to the commerce-db repository
# (Flyway); this is only the server it runs on.
module "commerce_db" {
  source = "../../modules/postgres"

  identifier             = "larkspan-commerce"
  database_name          = "larkspan"
  instance_class         = "db.r6g.xlarge"
  subnet_ids             = data.terraform_remote_state.network.outputs.database_subnets
  vpc_security_group_ids = [data.terraform_remote_state.network.outputs.data_security_group_id]
}

resource "aws_elasticache_subnet_group" "cache" {
  name       = "larkspan-cache"
  subnet_ids = data.terraform_remote_state.network.outputs.private_subnets
}

# catalog-service's cache. Losing it costs a cold cache, nothing more.
resource "aws_elasticache_replication_group" "catalog_cache" {
  replication_group_id = "larkspan-catalog-cache"
  description          = "catalog-service cache"
  engine               = "redis"
  engine_version       = "7.1"
  node_type            = "cache.r7g.large"
  num_cache_clusters   = 2
  port                 = 6379
  subnet_group_name    = aws_elasticache_subnet_group.cache.name
  security_group_ids   = [data.terraform_remote_state.network.outputs.data_security_group_id]
}

# review-service's store.
resource "mongodbatlas_advanced_cluster" "reviews" {
  project_id   = var.atlas_project_id
  name         = "reviews"
  cluster_type = "REPLICASET"

  replication_specs {
    region_configs {
      provider_name = "AWS"
      region_name   = "US_WEST_2"
      priority      = 7
      electable_specs {
        instance_size = "M30"
        node_count    = 3
      }
    }
  }
}

variable "atlas_project_id" {
  description = "The MongoDB Atlas project the reviews cluster belongs to."
  type        = string
}
