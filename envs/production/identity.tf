# What each service may read and who it runs as. Keyed by service image name;
# the Kubernetes names they meet in platform-deploy are stated explicitly.

# One Secrets Manager secret per service that has secrets. External Secrets
# (in the cluster) copies each into a Kubernetes Secret of the service's name.
locals {
  secrets = {
    "larkspan-catalog-service"   = "larkspan/catalog-service"
    "larkspan-inventory-service" = "larkspan/inventory-service"
    "larkspan-order-service"     = "larkspan/order-service"
    "larkspan-payment-service"   = "larkspan/payment-service"
    "larkspan-reporting"         = "larkspan/reporting"
  }

  # One IAM role per service, assumed through its Kubernetes ServiceAccount
  # (IAM roles for service accounts).
  service_roles = {
    "larkspan-catalog-service"   = { role = "larkspan-catalog-service", service_account = "larkspan-catalog-service" }
    "larkspan-inventory-service" = { role = "larkspan-inventory-service", service_account = "larkspan-inventory-service" }
    "larkspan-order-service"     = { role = "larkspan-order-service", service_account = "larkspan-order-service" }
    "larkspan-payment-service"   = { role = "larkspan-payment-service", service_account = "larkspan-payment-service" }
    "larkspan-reporting"         = { role = "larkspan-reporting", service_account = "larkspan-reporting" }
    "larkspan-review-service"    = { role = "larkspan-review-service", service_account = "larkspan-review-service" }
    "larkspan-storefront-bff"    = { role = "larkspan-storefront-bff", service_account = "larkspan-storefront-bff" }
    "larkspan-storefront-web"    = { role = "larkspan-storefront-web", service_account = "larkspan-storefront-web" }
  }
}

resource "aws_secretsmanager_secret" "service" {
  for_each = local.secrets

  name        = each.value
  description = "Credentials for ${each.key}; copied into the cluster by External Secrets"
}

resource "aws_iam_role" "service" {
  for_each = local.service_roles

  name = each.value.role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = module.eks.oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${module.eks.oidc_provider}:sub" = "system:serviceaccount:larkspan:${each.value.service_account}"
        }
      }
    }]
  })
}

# reporting writes its nightly exports here.
resource "aws_s3_bucket" "reports" {
  bucket = "larkspan-reports"
}

resource "aws_iam_role_policy" "reporting_exports" {
  name = "exports"
  role = aws_iam_role.service["larkspan-reporting"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "${aws_s3_bucket.reports.arn}/*"
    }]
  })
}
