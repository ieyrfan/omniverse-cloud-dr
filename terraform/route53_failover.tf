variable "domain_name" {
  description = "The domain name for the application (e.g., myportfolio.com)"
  default     = "dr-portfolio.local"
}

# Example of looking up your domain in AWS
# data "aws_route53_zone" "primary" {
#   name = var.domain_name
# }

# ==============================================================================
# GLOBAL TRAFFIC ROUTING (ROUTE 53 ACTIVE-PASSIVE FAILOVER)
# ==============================================================================

# 1. Health Check for Primary Region ALB
# Route53 constantly pings this to see if US-East is alive.
resource "aws_route53_health_check" "primary_health" {
  fqdn              = aws_lb.web_alb.dns_name
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = "30"

  tags = {
    Name = "${var.environment}-primary-health-check"
  }
}

# 2. Primary Record (Routes traffic to US-East normally)
# resource "aws_route53_record" "www-primary" {
#   zone_id = data.aws_route53_zone.primary.zone_id
#   name    = "www.${var.domain_name}"
#   type    = "A"
#   
#   failover_routing_policy {
#     type = "PRIMARY"
#   }
# 
#   set_identifier  = "primary-region"
#   health_check_id = aws_route53_health_check.primary_health.id
# 
#   alias {
#     name                   = aws_lb.web_alb.dns_name
#     zone_id                = aws_lb.web_alb.zone_id
#     evaluate_target_health = true
#   }
# }

# 3. Secondary (DR) Record (Routes traffic to US-West ONLY if US-East fails)
# resource "aws_route53_record" "www-dr" {
#   zone_id = data.aws_route53_zone.primary.zone_id
#   name    = "www.${var.domain_name}"
#   type    = "A"
#   
#   failover_routing_policy {
#     type = "SECONDARY"
#   }
# 
#   set_identifier  = "secondary-region"
# 
#   alias {
#     name                   = "dr-alb-dns-name-here" # In a full deployment, this points to DR region ALB
#     zone_id                = "dr-alb-zone-id"
#     evaluate_target_health = true
#   }
# }
