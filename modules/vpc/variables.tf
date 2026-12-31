variable "name" {
  description = "Name prefix for every resource, e.g. orbitcart-dev-apse2."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,40}$", var.name))
    error_message = "name must be 3-41 characters: lowercase letters, numbers and hyphens, starting with a letter."
  }
}

variable "cidr_block" {
  description = "VPC CIDR. Must be a /16; subnets are carved from it."
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0)) && endswith(var.cidr_block, "/16")
    error_message = "cidr_block must be a valid IPv4 /16, e.g. 10.20.0.0/16."
  }
}

variable "azs" {
  description = "Availability Zones to use (2 or 3), e.g. [\"ap-southeast-2a\", \"ap-southeast-2b\", \"ap-southeast-2c\"]."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2 && length(var.azs) <= 3 && length(distinct(var.azs)) == length(var.azs)
    error_message = "azs must list 2 or 3 different Availability Zones."
  }
}

variable "nat_gateway_mode" {
  description = "single = one NAT for all AZs (dev), one_per_az = one NAT per AZ (prod), none = no internet egress from private subnets."
  type        = string
  default     = "single"

  validation {
    condition     = contains(["single", "one_per_az", "none"], var.nat_gateway_mode)
    error_message = "nat_gateway_mode must be single, one_per_az or none."
  }
}

variable "flow_log_retention_days" {
  description = "How long VPC flow logs are kept in CloudWatch."
  type        = number
  default     = 30

  validation {
    condition     = contains([7, 14, 30, 60, 90, 180, 365], var.flow_log_retention_days)
    error_message = "flow_log_retention_days must be one of 7, 14, 30, 60, 90, 180, 365."
  }
}

variable "tags" {
  description = "Extra tags for every resource (provider default_tags still apply)."
  type        = map(string)
  default     = {}
}
