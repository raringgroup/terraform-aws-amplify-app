## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
## ----------------------------------------------------------------------------
##
##  examples/hello-world/ssl.tf
##
##  ACM certificate for the example domain, validated through Route 53.
## ----------------------------------------------------------------------------

resource "aws_acm_certificate" "this" {
  count = module.context.enabled ? 1 : 0

  domain_name       = module.context.domain_name
  validation_method = "DNS"
  tags              = module.context.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "certificate_validation" {
  for_each = module.context.enabled ? {
    for o in one(aws_acm_certificate.this[*].domain_validation_options) : o.domain_name => o
  } : {}

  zone_id         = one(aws_route53_zone.public[*].zone_id)
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "this" {
  count = module.context.enabled ? 1 : 0

  certificate_arn         = one(aws_acm_certificate.this[*].arn)
  validation_record_fqdns = [for r in aws_route53_record.certificate_validation : r.fqdn]
}
