# One ECR repository per service image, named after the image. Each service's
# pipeline (platform-pipelines' service-build) pushes there.
locals {
  images = {
    "larkspan-catalog-service"     = "Go"
    "larkspan-inventory-service"   = "ASP.NET Core"
    "larkspan-order-service"       = "Spring Boot"
    "larkspan-order-events-bridge" = "Spring Boot"
    "larkspan-payment-service"     = "FastAPI"
    "larkspan-review-service"      = "Express"
    "larkspan-storefront-bff"      = "Apollo"
    "larkspan-storefront-web"      = "React"
    "larkspan-reporting"           = "Django"
    "larkspan-partner-portal"      = "Laravel"
    "larkspan-warehouse"           = "Rails"
  }
}

resource "aws_ecr_repository" "image" {
  for_each = local.images

  name                 = each.key
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    stack = each.value
  }
}

resource "aws_ecr_lifecycle_policy" "image" {
  for_each   = aws_ecr_repository.image
  repository = each.value.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the last 50 images"
      selection    = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 50 }
      action       = { type = "expire" }
    }]
  })
}
