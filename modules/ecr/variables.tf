variable "name_prefix" {
  description = "Prefix for repository names and the KMS alias, e.g. orbitcart gives orbitcart/order-api."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.name_prefix))
    error_message = "name_prefix must be 2-31 characters: lowercase letters, numbers and hyphens, starting with a letter."
  }
}

variable "repositories" {
  description = "One repository per service, e.g. [\"order-api\", \"cart-api\"]."
  type        = list(string)

  validation {
    condition     = length(var.repositories) > 0 && alltrue([for r in var.repositories : can(regex("^[a-z][a-z0-9-]{1,60}$", r))])
    error_message = "repositories must be a non-empty list of lowercase names (letters, numbers, hyphens)."
  }

  validation {
    condition     = length(distinct(var.repositories)) == length(var.repositories)
    error_message = "repositories must not contain duplicates."
  }
}

variable "keep_last_images" {
  description = "How many tagged images to keep per repository. Older ones are deleted; this is how far back you can roll back."
  type        = number
  default     = 10

  validation {
    condition     = var.keep_last_images >= 1 && var.keep_last_images <= 100
    error_message = "keep_last_images must be between 1 and 100."
  }
}

variable "force_delete" {
  description = "Allow destroying repositories that still contain images. true for dev (destroyed every session), false for prod."
  type        = bool
  default     = false
}

variable "pull_account_ids" {
  description = "Other AWS accounts allowed to pull images (e.g. the prod account), so images are promoted without rebuilding."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.pull_account_ids : can(regex("^[0-9]{12}$", id))])
    error_message = "pull_account_ids must be 12-digit AWS account IDs."
  }
}

variable "tags" {
  description = "Extra tags for every resource (provider default_tags still apply)."
  type        = map(string)
  default     = {}
}
