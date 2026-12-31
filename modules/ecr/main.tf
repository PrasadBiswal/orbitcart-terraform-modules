data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  repositories       = toset(var.repositories)
  cross_account_pull = length(var.pull_account_ids) > 0
  pull_principals    = [for id in var.pull_account_ids : "arn:aws:iam::${id}:root"]
}

# ---------- KMS key: all repositories are encrypted with our own key ----------

resource "aws_kms_key" "ecr" {
  description             = "${var.name_prefix} ECR images"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [{
        Sid       = "AccountAdministration"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      }],
      # Pulling an encrypted image from another account also needs decrypt on this key, and only through ECR.
      [for _ in local.cross_account_pull ? [1] : [] : {
        Sid       = "CrossAccountPullThroughEcrOnly"
        Effect    = "Allow"
        Principal = { AWS = local.pull_principals }
        Action    = ["kms:Decrypt", "kms:DescribeKey"]
        Resource  = "*"
        Condition = { StringEquals = { "kms:ViaService" = "ecr.${data.aws_region.current.region}.amazonaws.com" } }
      }]
    )
  })

  tags = merge(var.tags, { Name = "${var.name_prefix}-ecr" })
}

resource "aws_kms_alias" "ecr" {
  name          = "alias/${var.name_prefix}-ecr"
  target_key_id = aws_kms_key.ecr.key_id
}

# ---------- Repositories ----------

resource "aws_ecr_repository" "this" {
  for_each = local.repositories

  name                 = "${var.name_prefix}/${each.key}"
  image_tag_mutability = "IMMUTABLE" # a tag (git SHA) can never point to a different image
  force_delete         = var.force_delete

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = aws_kms_key.ecr.arn
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}/${each.key}", Service = each.key })
}

# Untagged layers go after 1 day; only the newest N tagged images stay.
resource "aws_ecr_lifecycle_policy" "this" {
  for_each = aws_ecr_repository.this

  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Delete untagged images after 1 day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Keep the last ${var.keep_last_images} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.keep_last_images
        }
        action = { type = "expire" }
      }
    ]
  })
}

# Only created when other accounts need to pull (e.g. prod pulling the image dev already tested).
resource "aws_ecr_repository_policy" "cross_account_pull" {
  for_each = local.cross_account_pull ? aws_ecr_repository.this : {}

  repository = each.value.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "CrossAccountPull"
      Effect    = "Allow"
      Principal = { AWS = local.pull_principals }
      Action    = ["ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer", "ecr:BatchCheckLayerAvailability"]
    }]
  })
}
