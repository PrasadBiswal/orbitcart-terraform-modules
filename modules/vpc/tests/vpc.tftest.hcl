# Unit tests: plan only, with a mock AWS provider, so nothing is created and no credentials are needed.

mock_provider "aws" {}

variables {
  name       = "orbitcart-test-apse2"
  cidr_block = "10.20.0.0/16"
  azs        = ["ap-southeast-2a", "ap-southeast-2b", "ap-southeast-2c"]
}

run "three_tiers_across_three_azs" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 3 && length(aws_subnet.private) == 3 && length(aws_subnet.data) == 3
    error_message = "Expected 3 public, 3 private and 3 data subnets."
  }

  assert {
    condition     = aws_subnet.public[0].cidr_block == "10.20.0.0/24" && aws_subnet.private[0].cidr_block == "10.20.16.0/20" && aws_subnet.data[0].cidr_block == "10.20.64.0/24"
    error_message = "Subnet CIDR plan is not what the module documents."
  }
}

run "public_subnets_never_assign_public_ips" {
  command = plan

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "Public subnets must not auto-assign public IPs."
  }
}

run "single_nat_by_default" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.this) == 1 && length(aws_route.private_nat) == 3
    error_message = "Default mode should create 1 NAT shared by all 3 private route tables."
  }
}

run "one_nat_per_az" {
  command = plan

  variables {
    nat_gateway_mode = "one_per_az"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "one_per_az should create 3 NAT gateways."
  }
}

run "no_nat" {
  command = plan

  variables {
    nat_gateway_mode = "none"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0 && length(aws_route.private_nat) == 0
    error_message = "none should create no NAT and no default route for private subnets."
  }
}

run "rejects_cidr_that_is_not_slash_16" {
  command = plan

  variables {
    cidr_block = "10.20.0.0/24"
  }

  expect_failures = [var.cidr_block]
}

run "rejects_duplicate_azs" {
  command = plan

  variables {
    azs = ["ap-southeast-2a", "ap-southeast-2a"]
  }

  expect_failures = [var.azs]
}
