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
##  examples/web-compute/_outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "app_id" {
  value       = module.amplify.app_id
  description = "ID of the Amplify app"
}

output "default_domain" {
  value       = module.amplify.default_domain
  description = "Default domain of the Amplify app"
}

output "compute_role_arn" {
  value       = module.amplify.compute_role_arn
  description = "ARN of the compute role"
}
