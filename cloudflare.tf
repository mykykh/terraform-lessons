provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

resource "cloudflare_zone" "domain" {
  account_id = var.cloudflare_account_id
  zone       = var.domain
}

resource "cloudflare_record" "delegation" {
  for_each = {
    "0" = 0
    "1" = 1
    "2" = 2
    "3" = 3
  }

  zone_id = cloudflare_zone.domain.id
  name    = "aws"
  type    = "NS"
  content = aws_route53_zone.subdomain.name_servers[each.value]
  ttl     = 3600
}
