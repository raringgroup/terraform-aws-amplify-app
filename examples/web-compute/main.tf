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
##  examples/web-compute/main.tf
##
##  Server-side rendered app on the WEB_COMPUTE platform with a managed compute role and CDN cache configuration.
## ----------------------------------------------------------------------------

module "amplify" {
  source = "../.."

  context = module.context.self

  platform    = "WEB_COMPUTE"
  description = "Server-side rendered app"

  github_organization = var.github_organization
  github_repo         = var.github_repo
  github_access_token = var.github_access_token

  # Role the server-side rendering runtime assumes.
  enable_compute_role      = true
  compute_role_policy_arns = ["arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"]
  cache_config_type        = "AMPLIFY_MANAGED"

  environment_variables = {
    AMPLIFY_MONOREPO_APP_ROOT = "."
  }

  branch_configuration = {
    main = {
      create_webhook = true
      framework      = "Next.js - SSR"
      stage          = "PRODUCTION"
    }
  }
}
