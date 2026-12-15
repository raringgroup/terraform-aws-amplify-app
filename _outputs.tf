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
##  _outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "app_id" {
  value       = one(aws_amplify_app.default[*].id)
  description = "ID of the Amplify app."
}

output "app_arn" {
  value       = one(aws_amplify_app.default[*].arn)
  description = "ARN of the Amplify app."
}

output "app_name" {
  value       = one(aws_amplify_app.default[*].name)
  description = "Name of the Amplify app."
}

output "default_domain" {
  value       = one(aws_amplify_app.default[*].default_domain)
  description = "Default domain of the Amplify app (for example `d1234.amplifyapp.com`)."
}

output "platform" {
  value       = one(aws_amplify_app.default[*].platform)
  description = "Platform of the Amplify app (`WEB` or `WEB_COMPUTE`)."
}

output "branch_names" {
  value       = { for k, v in aws_amplify_branch.default : k => v.branch_name }
  description = "Map of branch key to Amplify branch name."
}

output "branch_arns" {
  value       = { for k, v in aws_amplify_branch.default : k => v.arn }
  description = "Map of branch key to Amplify branch ARN."
}

output "backend_environment_arns" {
  value       = { for k, v in aws_amplify_backend_environment.default : k => v.arn }
  description = "Map of branch key to backend environment ARN."
}

output "webhook_urls" {
  value       = { for k, v in aws_amplify_webhook.default : k => v.url }
  sensitive   = true
  description = "Map of branch key to webhook URL. The URL is a secret: anyone with it can start a build."
}

output "service_role_arn" {
  value       = local.service_role_arn
  description = "ARN of the IAM service role used by the app, or null."
}

output "compute_role_arn" {
  value       = local.compute_role_arn
  description = "ARN of the compute role used by a `WEB_COMPUTE` app, or null."
}

output "domain_name" {
  value       = try(aws_amplify_domain_association.default[0].domain_name, "")
  description = "Custom domain associated with the app."
}

output "sub_domain" {
  value       = try(aws_amplify_domain_association.default[0].sub_domain, [])
  description = "Sub domains of the custom domain association."
}

output "certificate_verification_dns_record" {
  value       = try(aws_amplify_domain_association.default[0].certificate_verification_dns_record, "")
  description = "DNS record that verifies the certificate of the custom domain."
}

output "additional_domain_names" {
  value       = { for k, v in aws_amplify_domain_association.additional : k => v.domain_name }
  description = "Map of additional domain names."
}

output "additional_sub_domains" {
  value       = { for k, v in aws_amplify_domain_association.additional : k => v.sub_domain }
  description = "Map of additional domain name to sub domains."
}

output "additional_certificate_verification_dns_records" {
  value       = { for k, v in aws_amplify_domain_association.additional : k => v.certificate_verification_dns_record }
  description = "Map of additional domain name to certificate verification DNS record."
}
