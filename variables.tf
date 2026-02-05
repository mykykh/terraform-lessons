variable aws_region {
  type        = string
  description = "AWS region"
  default     = "eu-north-1"
}

variable aws_ssh_key_name {
  type        = string
  description = "AWS ssh key name"
}

variable cloudflare_account_id {
  type        = string
  description = "Cloudflare account id"
}

variable cloudflare_api_token {
  type        = string
  description = "Cloudflare api token"
}

variable domain {
  type        = string
  description = "Domain name"
}
