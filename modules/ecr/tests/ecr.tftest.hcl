# Unit tests: plan only, with a mock AWS provider, so nothing is created and no credentials are needed.

mock_provider "aws" {}

variables {
  name_prefix = "orbitcart"
  repositories = [
    "identity-api", "customer-api", "catalog-api", "inventory-api", "pricing-api", "cart-api",
    "order-api", "payment-api", "shipping-api", "notification-api", "review-api", "reporting-api",
  ]
}

run "one_repository_per_service" {
  command = plan

  assert {
    condition     = length(aws_ecr_repository.this) == 12
    error_message = "Expected 12 repositories."
  }

  assert {
    condition     = aws_ecr_repository.this["order-api"].name == "orbitcart/order-api"
    error_message = "Repositories must be named <name_prefix>/<service>."
  }
}

run "immutable_scanned_and_encrypted" {
  command = plan

  assert {
    condition     = alltrue([for r in aws_ecr_repository.this : r.image_tag_mutability == "IMMUTABLE"])
    error_message = "Every repository must use immutable tags."
  }

  assert {
    condition     = alltrue([for r in aws_ecr_repository.this : r.image_scanning_configuration[0].scan_on_push])
    error_message = "Every repository must scan images on push."
  }

  assert {
    condition     = alltrue([for r in aws_ecr_repository.this : r.encryption_configuration[0].encryption_type == "KMS"])
    error_message = "Every repository must be encrypted with KMS."
  }
}

run "lifecycle_keeps_last_images" {
  command = plan

  variables {
    keep_last_images = 15
  }

  assert {
    condition     = jsondecode(aws_ecr_lifecycle_policy.this["order-api"].policy).rules[1].selection.countNumber == 15
    error_message = "Lifecycle policy must keep exactly keep_last_images images."
  }
}

run "no_cross_account_policy_by_default" {
  command = plan

  assert {
    condition     = length(aws_ecr_repository_policy.cross_account_pull) == 0
    error_message = "No repository policy should exist when pull_account_ids is empty."
  }
}

run "cross_account_pull_when_requested" {
  command = plan

  variables {
    pull_account_ids = ["111111111111"]
  }

  assert {
    condition     = length(aws_ecr_repository_policy.cross_account_pull) == 12
    error_message = "Every repository needs a pull policy when pull_account_ids is set."
  }
}

run "rejects_invalid_names" {
  command = plan

  variables {
    repositories = ["Order API"]
  }

  expect_failures = [var.repositories]
}

run "rejects_duplicate_names" {
  command = plan

  variables {
    repositories = ["order-api", "order-api"]
  }

  expect_failures = [var.repositories]
}

run "rejects_bad_account_id" {
  command = plan

  variables {
    pull_account_ids = ["12345"]
  }

  expect_failures = [var.pull_account_ids]
}
