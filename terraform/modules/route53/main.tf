###############################################################################
# Module: Route53
# Manages the hosted zone and creates an A-alias record:
#   api.{domain} → ALB DNS name
###############################################################################

# ── Hosted Zone (must already exist in your AWS account) ──────────────────────
data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

# ── API subdomain → ALB ───────────────────────────────────────────────────────
resource "aws_route53_record" "api" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "api.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
